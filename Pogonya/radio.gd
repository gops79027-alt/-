extends Node
const TRACKS = [
	["Алина Орлова","Летели облака (ремикс)"],
	["АлСми","Деревенский звук"],
	["АК-47, Триагрутрика, Jahmal TGK, VibeTGK, Витя АК","Картель"],
	["АлСми","Карета"],
	["АлСми","Времена"],
	["Грибы","Копы"],
	["Joey Valence & Brae","Hooligang"],
	["Честный","Желаю"],
	["JUNIOR & GHETTO DOGS","Ват из лав"],
	["Каспийский Груз","Я бы уехал"],
	["Литвиненко","Оп, мусорок"],
	["Не будите спящих","Слышишь, мусор, не гони, ты путаешь берега"],
	["Нурминский","Зашумел район"],
	["Нурминский","За 105 двор, стреляю в упор"],
	["OLEG ЭГО, SEROVSKII, DIGIBAN, ДЭНАРО","Пацаны"],
	["Показушник","Слышишь, показушник, ну-ка тише будь, пацаны шутить не будут"],
	["Смешарики","От винта (Bass Boosted)"],
	["SQWOZ BAB & The First Station","АУФ"],
	["StaFFорд63","Дым — мой круговорот"],
	["Тони Раут","Блицкриг"],
	["Смешарики","Погоня (Bass Up)"]]
const COMMENT_CHANCE = 0.15
const RECT = Rect2(36,599,367,83)
var game
var panel
var offline = false
var flicker = false
var deck = Node3D.new()
var player = AudioStreamPlayer.new()
var request
var selected = 0
var enabled = true
var volume = 0.56
var duck = 0.0
var chance = RandomNumberGenerator.new()
var pending = false
var playing_time = 0.0
var loading = false
var failed = false
var artist
var title
var number
var progress
var level_panel
var level_text
var level_fill
var level_time = 0.0
var lcd = Label3D.new()

func setup(g):
	game = g
	g.add_child(self)
	add_child(player)
	player.playback_type = AudioServer.PLAYBACK_TYPE_STREAM
	player.finished.connect(func():
		if offline:
			player.play(0.0)
			sync()
		else: change(1))
	panel = g.box(g.hud,RECT.position.x,RECT.position.y,RECT.size.x,RECT.size.y,"0b1118a8")
	for s in [0,1]:
		var x = 312*s
		g.box(panel,x,0,55,80,"a4bec217")
		var arrow = g.label(panel,x+2,0,52,79,22,"▶" if s else "◀",g.GOLD)
		arrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		arrow.add_theme_constant_override("outline_size",0)
		g.box(panel,x+(16 if s==0 else 35),28,4,24,g.GOLD)
	number = g.label(panel,67,6,66,30,15,"",g.GOLD)
	artist = marquee(panel,136,6,164,15,"bccadd")
	title = marquee(panel,67,37,233,19,"ffffff")
	g.box(panel,0,80,367,3,"b1c7d052")
	progress = g.box(panel,0,80,0,3,g.GOLD)
	level_panel = g.box(panel,55,0,257,80,"10192a")
	g.label(level_panel,14,9,156,31,17,"МАГНИТОЛА")
	level_text = g.label(level_panel,172,8,70,33,19,"",g.GOLD)
	level_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	g.box(level_panel,14,49,228,12,"3a485e")
	level_fill = g.box(level_panel,14,49,0,12,g.GOLD)
	for i in range(1,20): g.box(level_panel,14+i*11.4,49,2,12,"10192a")
	level_panel.hide()
	make_deck(g.hero)
	refresh()

func marquee(panel,x,y,w,font,tint):
	var window = Control.new()
	window.clip_contents = true
	window.position = Vector2(x,y)
	window.size = Vector2(w,32)
	panel.add_child(window)
	return game.label(window,0,0,w,32,font,"",tint)

func make_deck(car):
	# A twin-knob head unit mounted in the wood fascia above the vents.
	car.box(0.13,0.835,-0.461,0.246,0.086,0.036,"b3ae9f")
	car.box(0.13,0.835,-0.441,0.24,0.08,0.012,"1a1b20")
	car.box(0.13,0.849,-0.434,0.15,0.038,0.005,"090e12")
	for x in [0.034,0.226]:
		car.disc(x,0.837,-0.43,0.019,0.019,"a59f8b")
		car.disc(x,0.837,-0.419,0.016,0.005,"303137")
		car.box(x,0.847,-0.415,0.002,0.008,0.002,"ffbf42")
	for i in 6:
		car.box(0.068+i*0.025,0.812,-0.432,0.022,0.013,0.01,"484a4e")
		car.box(0.068+i*0.025,0.814,-0.426,0.01,0.002,0.002,"ffb43c")
	car.add_child(deck)
	car.flush(deck,true)
	lcd.font_size = 48
	lcd.outline_size = 0
	lcd.pixel_size = 0.00042
	lcd.position = Vector3(0.108,0.85,-0.43)
	lcd.modulate = Color("ffc153")
	deck.add_child(lcd)

func refresh():
	var track = TRACKS[selected]
	number.text = "%02d / %02d" % [selected+1,TRACKS.size()]
	artist.text = track[0]
	title.text = track[1]
	if loading: title.text = "Загрузка…"
	if failed: title.text = "Ошибка загрузки"
	if not enabled: title.text = "Пауза  •  B"
	lcd.text = "MP3  %02d" % (selected+1) if enabled else "PAUSE"
	for line in [title,artist]:
		line.position.x = 0
		line.size.x = line.get_minimum_size().x

func apply_gain():
	player.volume_db = linear_to_db(maxf(volume,0.00001))-5-duck

func show_volume():
	level_time = 1.65
	level_text.text = "%d%%" % roundi(volume*100)
	level_fill.size.x = 228*volume
	level_panel.show()

func click(pos):
	var x = pos.x-RECT.position.x
	if x<55: change(-1)
	elif x>312: change(1)
	else: toggle()

func toggle():
	if not enabled and player.stream==null and not loading:
		change(0)
		return
	if failed:
		change(0)
		return
	enabled = not enabled
	sync()
	refresh()

func sync():
	player.stream_paused = game.state!="race" or not enabled or (offline and not flicker)

func cancel_request():
	if request!=null:
		request.cancel_request()
		request.queue_free()
		request = null
	loading = false

func stop():
	level_panel.hide()
	level_time = 0
	cancel_request()
	player.stream_paused = false
	player.stop()
	pending = false
	playing_time = 0.0
	progress.size.x = 0

func start():
	if enabled: change(0)
	else:
		stop()
		player.stream = null
		refresh()

func change(delta):
	stop()
	enabled = true
	failed = false
	selected = posmod(selected+delta,TRACKS.size())
	var file = "track%02d.mp3" % (selected+1)
	if OS.has_feature("web") and selected!=0:
		loading = true
		refresh()
		request = HTTPRequest.new()
		add_child(request)
		request.download_chunk_size = 512*1024
		request.timeout = 120
		request.request_completed.connect(downloaded.bind(request))
		var location = JavaScriptBridge.get_interface("window").location
		var url = JavaScriptBridge.create_object("URL","music/"+file,location.href).href
		if request.request(url)!=OK: unavailable()
	else:
		play_song(load("res://"+file))

func downloaded(result,status,_headers,body,source):
	if source!=request: return
	request.queue_free()
	request = null
	if result!=HTTPRequest.RESULT_SUCCESS or status!=200:
		unavailable()
		return
	play_song(AudioStreamMP3.load_from_buffer(body))

func unavailable():
	cancel_request()
	failed = true
	refresh()

func play_song(song):
	if song==null or song.get_length()<=0:
		unavailable()
		return
	loading = false
	player.stream = song
	apply_gain()
	player.play()
	sync()
	# One independent roll per actual playback, never per frame or unpause.
	pending = chance.randf()<COMMENT_CHANCE
	refresh()

func tick(dt):
	if offline: return
	if level_time>0:
		level_time = maxf(0,level_time-dt)
		if level_time==0: level_panel.hide()
	if not enabled or loading or failed or not player.playing: return
	playing_time += dt
	var busy = game.crowd.reply.playing or game.scene_event.voice.playing
	if pending and playing_time>=2.5 and not busy and not game.scene_event.active and volume>0 and game.volume>0 and not game.muted:
		pending = false
		game.crowd.say(game.crowd.RADIO)
		busy = true
	duck = move_toward(duck,12.0 if busy else 0.0,dt*(90 if busy else 17))
	apply_gain()
	progress.size.x = RECT.size.x*clampf(player.get_playback_position()/player.stream.get_length(),0,1)
	for line in [artist,title]:
		var excess = line.size.x-line.get_parent().size.x
		if excess>1:
			var phase = fposmod(playing_time,excess/38.0+4.0)
			line.position.x = -clampf((phase-2)*38,0,excess)

func _exit_tree():
	cancel_request()
	player.stream_paused = false
	player.stop()
	player.stream = null
