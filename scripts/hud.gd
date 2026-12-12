extends CanvasLayer

var info_label: Label
var message_label: Label
var player: AuraPlayer
var campaign: AuraCampaign
var message_seconds: float = 0.0
var refresh_seconds: float = 0.0


func _ready() -> void:
	player = get_parent().get_node("Player") as AuraPlayer
	campaign = get_parent() as AuraCampaign
	info_label = Label.new()
	info_label.position = Vector2(18.0, 14.0)
	info_label.add_theme_font_size_override("font_size", 18)
	add_child(info_label)

	message_label = Label.new()
	message_label.position = Vector2(18.0, 160.0)
	message_label.add_theme_font_size_override("font_size", 20)
	message_label.add_theme_color_override("font_color", Color(1.0, 0.88, 0.45))
	add_child(message_label)

	player.status_message.connect(show_message)
	campaign.player_message.connect(show_message)
	AuraProgression.progress_changed.connect(_refresh)
	_refresh()


func _process(delta: float) -> void:
	refresh_seconds -= delta
	if refresh_seconds <= 0.0:
		refresh_seconds = 0.2
		_refresh()
	message_seconds = maxf(0.0, message_seconds - delta)
	if message_seconds == 0.0:
		message_label.text = ""


func show_message(message: String) -> void:
	message_label.text = message
	message_seconds = 2.8


func _refresh() -> void:
	if (
		not is_instance_valid(info_label)
		or not is_instance_valid(player)
		or not is_instance_valid(campaign)
	):
		return
	var zone_theme: Dictionary = BossRoster.theme_for_level(campaign.current_level)
	var level_text: String = (
		"LEVEL %d / %d — %s" % [campaign.current_level, campaign.MAX_LEVEL, zone_theme["zone"]]
	)
	if campaign.tutorial_stage > 0:
		level_text = "AURA TRAINING %d / 3" % campaign.tutorial_stage
	var boss_data: Dictionary = BossRoster.at_level(campaign.current_level)
	if not boss_data.is_empty():
		level_text += " — BOSS: %s" % boss_data["name"]
	if campaign.campaign_complete:
		level_text = "CAMPAIGN COMPLETE"
	info_label.text = (
		(
			"%s\nHearts: %d / %d    XP %d\n"
			% [
				level_text,
				player.health,
				player.max_health,
				AuraProgression.xp,
			]
		)
		+ (
			"Vision AURA %d (U)    Shield AURA %d (I)    Silencing AURA %d (O)\n"
			% [
				AuraProgression.levels["vision"],
				AuraProgression.levels["shield"],
				AuraProgression.levels["silencing"],
			]
		)
		+ (
			"Vision C (%ds) | Shield V (%ds, active %.1fs) | Silencing B (%ds)\n"
			% [
				ceili(player.vision_cooldown),
				ceili(player.shield_cooldown),
				player.shield_seconds,
				ceili(player.silencing_cooldown),
			]
		)
		+ "Move A/D or arrows | Jump Z | Attack X"
		+ (
			"\nEXIT: " + campaign._exit_requirement()
			if not campaign._can_leave_stage()
			else "\nEXIT: travel to the glowing gate"
		)
	)
