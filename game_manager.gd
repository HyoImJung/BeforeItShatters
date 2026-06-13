extends Node

# 저장 파일 경로
const SAVE_PATH = "user://save.cfg"

# BGM
var bgm_enabled = true
var sfx_enabled = true
var cleared_stages = 0  # 0=없음, 1=튜토리얼, 2=R1, 3=R2

var current_bgm = ""

var bgm_player
var sfx_player

# 씬 경로
const SCENES = {
	"title": "res://title.tscn",
	"stage_menu": "res://stage_menu.tscn",
	"tutorial": "res://1stage.tscn",
	"stage_1": "res://2stage.tscn",
	"stage_2": "res://3stage.tscn",
}

const BGM_FILES = {
	"title": "res://asset/sound/start.wav",
	"stage": "res://asset/sound/stage.wav",
}

func _ready():
	var bgm = AudioStreamPlayer.new()
	bgm.name = "BGMPlayer"
	bgm.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(bgm)
	bgm_player = bgm
	bgm_player.finished.connect(_on_bgm_finished)
	
	var sfx = AudioStreamPlayer.new()
	sfx.name = "SFXPlayer"
	sfx.process_mode = Node.PROCESS_MODE_ALWAYS
	sfx.stream = load("res://asset/sound/select.mp3")
	add_child(sfx)
	sfx_player = sfx
	
	load_save()

# 씬 전환
func go_to_scene(scene_name: String):
	get_tree().change_scene_to_file(SCENES[scene_name])

# BGM 재생
func play_bgm(bgm_name: String):
	if current_bgm == bgm_name:
		return
	current_bgm = bgm_name
	if not bgm_enabled:
		return
	bgm_player.stream = load(BGM_FILES[bgm_name])
	bgm_player.play()

func _on_bgm_finished():
	if bgm_enabled:
		bgm_player.play()

func stop_bgm():
	bgm_player.stop()
	current_bgm = ""

# BGM on/off
func set_bgm(value: bool):
	bgm_enabled = value
	if value:
		if current_bgm != "":
			bgm_player.stream = load(BGM_FILES[current_bgm])
			bgm_player.play()
	else:
		bgm_player.stop()
	save_game()

# 효과음 on/off
func set_sfx(value: bool):
	sfx_enabled = value
	save_game()

# 효과음 재생 (sfx_enabled 체크)
func play_sfx(player):
	if sfx_enabled:
		player.play()

func play_select_sound():
	if sfx_enabled:
		sfx_player.play()

# 스테이지 클리어
func clear_stage(stage_num: int):
	if stage_num > cleared_stages:
		cleared_stages = stage_num
	save_game()

# 저장
func save_game():
	var config = ConfigFile.new()
	config.set_value("save", "cleared_stages", cleared_stages)
	config.set_value("settings", "bgm_enabled", bgm_enabled)
	config.set_value("settings", "sfx_enabled", sfx_enabled)
	config.save(SAVE_PATH)

# 불러오기
func load_save():
	var config = ConfigFile.new()
	if config.load(SAVE_PATH) == OK:
		cleared_stages = config.get_value("save", "cleared_stages", 0)
		bgm_enabled = config.get_value("settings", "bgm_enabled", true)
		sfx_enabled = config.get_value("settings", "sfx_enabled", true)

# 저장 초기화
func reset_save():
	cleared_stages = 0
	save_game()
