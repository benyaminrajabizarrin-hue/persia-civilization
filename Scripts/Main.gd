extends Control

const SAVE_PATH := "user://تمدن_پارس_ذخیره.json"
# رابط مینیمال و فشرده با الهام از شبیه‌سازهای زندگی
const GOLD := Color("#D7A83E")
const PANEL := Color("#FFFFFF")
const PANEL_LIGHT := Color("#F7F7F5")
const BG := Color("#F1F1EE")
const MUTED := Color("#777A80")
const TEXT := Color("#25282D")
const BORDER := Color("#E2E2DE")
const BLUE := Color("#243B53")
const BLUE_LIGHT := Color("#38536F")

var data: Dictionary = {}
var body: VBoxContainer
var screen_layout: VBoxContainer
var topbar: VBoxContainer
var active_page := "حکومت"
var notice := ""
var event_window: Window

func _ready() -> void:
	randomize()
	_load_game()
	_build_ui()

func _default_data() -> Dictionary:
	return {
		"year": 1, "gold": 1500, "people": 120, "food": 360, "culture": 0, "relations": {"عیلام": 45, "لیدیه": 40, "بابل": 55}, "cities": [{"name":"پاسارگاد","level":1,"population":24},{"name":"هگمتانه","level":1,"population":18},{"name":"شوش","level":1,"population":16}],
		"happiness": 72, "science": 0, "level": 1, "land": 3,
		"tax_rate": 10, "stability": 76, "prestige": 10, "age": 28,
		"reign": 1, "king": "آریامهر", "heir": "اردشیر",
		"army": 40, "policy": "متعادل",
		"buildings": {"farm": 2, "house": 1, "market": 1, "library": 0, "barracks": 0, "aqueduct": 0},
		"research": [], "unlocked_tech": [], "diplomacy_log": ["آغاز روابط خارجی شاهنشاهی."],
		"factions": {"کشاورزان": 70, "بازرگانان": 66, "دانشمندان": 55, "مردم": 72, "اشراف": 61},
		"provinces": [
			{"name":"پارس","people":65,"loyalty":84,"resource":"غله","level":1},
			{"name":"ماد","people":35,"loyalty":74,"resource":"آهن","level":1},
			{"name":"خوزستان","people":20,"loyalty":68,"resource":"خرما","level":1},
			{"name":"کرمان","people":16,"loyalty":70,"resource":"مس","level":1},
			{"name":"پارت","people":22,"loyalty":66,"resource":"اسب","level":1},
			{"name":"باختر","people":18,"loyalty":64,"resource":"سنگ لاجورد","level":1},
			{"name":"سغد","people":14,"loyalty":62,"resource":"ابریشم","level":1},
			{"name":"ارمنستان","people":12,"loyalty":60,"resource":"چوب","level":1}
		],
		"advisors": [
			{"name":"بزرگمهر","role":"وزیر خرد","skill":8,"loyalty":78},
			{"name":"مهرنوش","role":"وزیر خزانه","skill":9,"loyalty":72},
			{"name":"اردوان","role":"فرماندار کل","skill":7,"loyalty":68}
		],
		"history": ["سال نخست: تاج‌گذاری و آغاز فرمانروایی آریامهر."],
		"ruler": {"name":"آریامهر","hair":"مشکی","hair_style":"موج‌دار","clothes":"شنل شاهنشاهی","appearance_age":28,"eyes":"قهوه‌ای","skin":"گندمی","accessory":"تاج طلایی","trait":"خردمند","emblem":"👑","bio":"فرمانروای جوان دودمان پارس."},
		"family": [{"name":"آریامهر","role":"پادشاه","age":28,"parent":"—"},{"name":"اردشیر","role":"وارث","age":12,"parent":"آریامهر"},{"name":"آتوسا","role":"خواهر","age":24,"parent":"—"},{"name":"داریوش بزرگ","role":"نیای دودمان","age":65,"parent":"—"}],
		"friends": ["فرماندار پارس","دانشمند دربار"], "rivals": ["مدعی تاج‌وتخت"], "alliances": ["پیمان دوستی با بابل"], "realms": [{"name":"بابل","power":48,"relation":55,"status":"مستقل"},{"name":"عیلام","power":34,"relation":45,"status":"مستقل"},{"name":"لیدیه","power":62,"relation":40,"status":"مستقل"},{"name":"ماد","power":38,"relation":74,"status":"هم‌پیمان"},{"name":"باختر","power":43,"relation":52,"status":"مستقل"},{"name":"آشور","power":70,"relation":30,"status":"مستقل"},{"name":"ارمنستان","power":31,"relation":48,"status":"مستقل"},{"name":"مصر","power":78,"relation":25,"status":"مستقل"}], "war_log": ["آغاز دوران صلح و سازندگی."], "campaigns": 0, "selected_realm": "بابل"
	}

func _load_game() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
		if file:
			var loaded = JSON.parse_string(file.get_as_text())
			if loaded is Dictionary:
				data = loaded
	if data.is_empty():
		data = _default_data()
	_normalize_data()
	_save_game()

func _normalize_data() -> void:
	var defaults := _default_data()
	for key in defaults:
		if not data.has(key):
			data[key] = defaults[key]
	for key in defaults.buildings:
		if not data.buildings.has(key):
			data.buildings[key] = defaults.buildings[key]
	for key in defaults.factions:
		if not data.factions.has(key):
			data.factions[key] = defaults.factions[key]
	if not (data.ruler is Dictionary): data.ruler = defaults.ruler.duplicate(true)
	if not (data.family is Array): data.family = defaults.family.duplicate(true)
	if not (data.realms is Array): data.realms = defaults.realms.duplicate(true)
	if not (data.war_log is Array): data.war_log = defaults.war_log.duplicate(true)
	if not data.has("campaigns"): data.campaigns = 0
	if not data.has("selected_realm"): data.selected_realm = "بابل"
	if not (data.friends is Array): data.friends = defaults.friends.duplicate(true)
	if not (data.rivals is Array): data.rivals = defaults.rivals.duplicate(true)
	if not (data.alliances is Array): data.alliances = defaults.alliances.duplicate(true)
	for key in defaults:
		if data[key] is Dictionary and defaults[key] is Dictionary:
			for nested_key in defaults[key]:
				if not data[key].has(nested_key):
					data[key][nested_key] = defaults[key][nested_key]
	if not (data.provinces is Array) or data.provinces.is_empty(): data.provinces = defaults.provinces.duplicate(true)
	if not (data.advisors is Array) or data.advisors.is_empty(): data.advisors = defaults.advisors.duplicate(true)
	if not (data.cities is Array) or data.cities.is_empty(): data.cities = defaults.cities.duplicate(true)

func _save_game() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data))

func _build_ui() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	var background := ColorRect.new()
	background.color = BG
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)
	var safe := MarginContainer.new()
	safe.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	safe.add_theme_constant_override("margin_left", 9)
	safe.add_theme_constant_override("margin_right", 9)
	safe.add_theme_constant_override("margin_top", 7)
	safe.add_theme_constant_override("margin_bottom", 7)
	add_child(safe)
	screen_layout = VBoxContainer.new()
	screen_layout.add_theme_constant_override("separation", 5)
	safe.add_child(screen_layout)
	topbar = VBoxContainer.new()
	topbar.add_theme_constant_override("separation", 0)
	screen_layout.add_child(topbar)
	_header_card()
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	scroll.size_flags_stretch_ratio = 1.0
	screen_layout.add_child(scroll)
	body = VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 6)
	body.layout_direction = Control.LAYOUT_DIRECTION_RTL
	scroll.add_child(body)
	match active_page:
		"حکومت":
			_page_government()
		"نقشه": _page_map()
		"فرماندهی": _page_command()
		"اقتصاد": _page_economy()
		"شهرها": _page_cities()
		"فناوری": _page_technology()
		"دیپلماسی": _page_diplomacy()
		"استان‌ها": _page_provinces()
		"دربار": _page_court()
		"شخصیت": _page_character()
		"خاندان": _page_family()
		"سال‌نامه": _page_history()
		"بیشتر": _page_more()
	if notice != "":
		_panel_start()
		_label(notice, 13, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
		_panel_end()
	_navigation()



func _header_card() -> void:
	var card := PanelContainer.new()
	var card_style := StyleBoxFlat.new()
	card_style.bg_color = BLUE
	card_style.set_corner_radius_all(12)
	card_style.content_margin_left = 10
	card_style.content_margin_right = 10
	card_style.content_margin_top = 7
	card_style.content_margin_bottom = 7
	card.add_theme_stylebox_override("panel", card_style)
	topbar.add_child(card)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	card.add_child(row)
	var emblem := Label.new()
	emblem.text = str(data.ruler.get("emblem", "👑"))
	emblem.add_theme_font_size_override("font_size", 23)
	emblem.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(emblem)
	var identity := VBoxContainer.new()
	identity.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	identity.add_theme_constant_override("separation", 1)
	row.add_child(identity)
	var title := Label.new()
	title.text = str(data.ruler.get("name", data.king)) + "  ·  تمدن پارس"
	title.add_theme_font_size_override("font_size", 15)
	title.add_theme_color_override("font_color", Color("#FFFFFF"))
	identity.add_child(title)
	var subtitle := Label.new()
	subtitle.text = "سال %d  ·  %d ساله  ·  دوره %d" % [data.year, data.age, data.reign]
	subtitle.add_theme_font_size_override("font_size", 10)
	subtitle.add_theme_color_override("font_color", Color("#D8E5F4"))
	identity.add_child(subtitle)
	var treasury := Label.new()
	treasury.text = "🪙 %s" % _num(data.gold)
	treasury.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	treasury.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	treasury.custom_minimum_size = Vector2(68, 34)
	treasury.add_theme_font_size_override("font_size", 12)
	treasury.add_theme_color_override("font_color", Color("#FFE1A6"))
	var treasury_style := StyleBoxFlat.new()
	treasury_style.bg_color = Color("#304F70")
	treasury_style.set_corner_radius_all(9)
	treasury.add_theme_stylebox_override("normal", treasury_style)
	treasury.pressed.connect(func(): active_page = "اقتصاد"; _build_ui())
	var treasury_button := Button.new()
	treasury_button.text = treasury.text
	treasury_button.custom_minimum_size = Vector2(70, 34)
	treasury_button.add_theme_font_size_override("font_size", 12)
	treasury_button.add_theme_color_override("font_color", Color("#FFE1A6"))
	treasury_button.add_theme_stylebox_override("normal", treasury_style)
	treasury_button.pressed.connect(func(): active_page = "اقتصاد"; _build_ui())
	row.add_child(treasury_button)
	var profile := Button.new()
	profile.text = "👤"
	profile.custom_minimum_size = Vector2(34, 34)
	profile.add_theme_font_size_override("font_size", 17)
	profile.add_theme_color_override("font_color", BLUE)
	var profile_style := StyleBoxFlat.new()
	profile_style.bg_color = Color("#FFFFFF")
	profile_style.set_corner_radius_all(9)
	profile.add_theme_stylebox_override("normal", profile_style)
	profile.pressed.connect(func(): active_page = "شخصیت"; _build_ui())
	row.add_child(profile)

func _stats() -> void:
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 5)
	grid.add_theme_constant_override("v_separation", 5)
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(grid)
	_stat_card(grid, "خزانه", _num(data.gold))
	_stat_card(grid, "مردم", _num(data.people))
	_stat_card(grid, "غذا", _num(data.food))
	_stat_card(grid, "رضایت", "%d٪" % data.happiness)



func _navigation() -> void:
	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 4)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	screen_layout.add_child(bar)
	var items := [
		["حکومت", "⌂", "حکومت"],
		["اقتصاد", "◈", "دارایی"],
		["نقشه", "◎", "سرزمین"],
		["بیشتر", "☷", "بیشتر"]
	]
	for item in items:
		var page: String = item[0]
		var button := Button.new()
		button.text = "%s\n%s" % [item[1], item[2]]
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.custom_minimum_size.y = 46
		button.add_theme_font_size_override("font_size", 11)
		var selected := active_page == page or (page == "بیشتر" and active_page in ["فرماندهی", "شخصیت", "شهرها", "فناوری", "دیپلماسی", "استان‌ها", "دربار", "سال‌نامه", "خاندان"])
		button.add_theme_color_override("font_color", BLUE if selected else MUTED)
		var style := StyleBoxFlat.new()
		style.bg_color = Color("#E4EDF7") if selected else PANEL
		style.border_color = Color("#C7D6E6") if selected else BORDER
		style.set_border_width_all(1)
		style.set_corner_radius_all(10)
		button.add_theme_stylebox_override("normal", style)
		var hover := style.duplicate()
		hover.bg_color = Color("#D8E6F4") if selected else Color("#F0F4F8")
		button.add_theme_stylebox_override("hover", hover)
		button.pressed.connect(func(): active_page = page; notice = ""; _build_ui())
		bar.add_child(button)
	var year_button := Button.new()
	year_button.text = "＋ سال"
	year_button.custom_minimum_size = Vector2(76, 46)
	year_button.add_theme_font_size_override("font_size", 13)
	year_button.add_theme_color_override("font_color", Color("#FFFFFF"))
	var year_style := StyleBoxFlat.new()
	year_style.bg_color = BLUE
	year_style.set_corner_radius_all(10)
	year_button.add_theme_stylebox_override("normal", year_style)
	var year_hover := year_style.duplicate()
	year_hover.bg_color = BLUE_LIGHT
	year_button.add_theme_stylebox_override("hover", year_hover)
	year_button.pressed.connect(_advance_year)
	bar.add_child(year_button)

func _page_more() -> void:
	_section("همه بخش‌های بازی")
	_text("هر بخش مستقل است؛ برای مدیریت قسمت‌های مختلف شاهنشاهی وارد بخش دلخواه شو.")
	var pages := [
		["شخصیت", "👤", "پروفایل و ظاهر فرمانروا"],
		["فرماندهی", "⚜", "حکومت‌ها و روابط قلمرویی"],
		["شهرها", "🏙", "شهرها و سازندگی"],
		["فناوری", "✧", "پژوهش و پیشرفت"],
		["دیپلماسی", "🤝", "پیمان‌ها و مذاکره"],
		["استان‌ها", "⌖", "استان‌ها و وفاداری"],
		["دربار", "♛", "وزیران و مشاوران"],
		["سال‌نامه", "▤", "تاریخچه دودمان"]
	]
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 7)
	grid.add_theme_constant_override("v_separation", 7)
	body.add_child(grid)
	for item in pages:
		var page: String = item[0]
		var card := PanelContainer.new()
		var style := StyleBoxFlat.new()
		style.bg_color = PANEL
		style.border_color = BORDER
		style.set_border_width_all(1)
		style.set_corner_radius_all(13)
		style.content_margin_left = 9
		style.content_margin_right = 9
		style.content_margin_top = 8
		style.content_margin_bottom = 8
		card.add_theme_stylebox_override("panel", style)
		grid.add_child(card)
		var content := VBoxContainer.new()
		content.add_theme_constant_override("separation", 3)
		card.add_child(content)
		var button := Button.new()
		button.text = "%s  %s" % [item[1], page]
		button.alignment = HORIZONTAL_ALIGNMENT_RIGHT
		button.custom_minimum_size.y = 34
		button.add_theme_font_size_override("font_size", 13)
		button.add_theme_color_override("font_color", GOLD)
		button.flat = true
		button.pressed.connect(func(): active_page = page; _build_ui())
		content.add_child(button)
		var detail := Label.new()
		detail.text = item[2]
		detail.add_theme_font_size_override("font_size", 10)
		detail.add_theme_color_override("font_color", MUTED)
		detail.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		content.add_child(detail)
	_section("ذخیره و پشتیبانی")
	_button("ذخیره بازی", _save_notice, PANEL_LIGHT)
	_panel_start()
	_label("پیشنهاد یا گزارش مشکل", 14, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	_label("benyaminrajabizarrin@gmail.com", 12, TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	_button("ارسال ایمیل به پشتیبانی", _open_support, PANEL_LIGHT)
	_panel_end()



func _page_government() -> void:
	_section("وضعیت شاهنشاهی")
	var status_grid := GridContainer.new()
	status_grid.columns = 2
	status_grid.add_theme_constant_override("h_separation", 7)
	status_grid.add_theme_constant_override("v_separation", 5)
	status_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(status_grid)
	_compact_meter(status_grid, "رضایت مردم", data.happiness)
	_compact_meter(status_grid, "معیشت", int(clamp(float(data.food) / max(1.0, float(data.people) * 3.0) * 100.0, 0.0, 100.0)))
	_compact_meter(status_grid, "دانش", int(clamp(float(data.science) + float(data.level - 1) * 12.0, 0.0, 100.0)))
	_compact_meter(status_grid, "شکوه", int(clamp(float(data.prestige), 0.0, 100.0)))

	var stats := HBoxContainer.new()
	stats.add_theme_constant_override("separation", 5)
	body.add_child(stats)
	_compact_stat(stats, "جمعیت", _num(data.people) + " هزار")
	_compact_stat(stats, "استان", str(data.provinces.size()))
	_compact_stat(stats, "غذا", _num(data.food))

	_section("رویدادهای اخیر")
	_panel_start()
	var history_start: int = max(0, data.history.size() - 2)
	if data.history.is_empty():
		_label("هنوز رویدادی ثبت نشده است.", 11, MUTED)
	else:
		for i in range(history_start, data.history.size()):
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 5)
			_current_card.add_child(row)
			var bullet := Label.new()
			bullet.text = "◆"
			bullet.add_theme_color_override("font_color", GOLD)
			bullet.add_theme_font_size_override("font_size", 9)
			row.add_child(bullet)
			var line := Label.new()
			line.text = str(data.history[i])
			line.add_theme_font_size_override("font_size", 11)
			line.add_theme_color_override("font_color", TEXT)
			line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			row.add_child(line)
	_panel_end()

	_section("فرمان‌های سلطنتی")
	var actions := GridContainer.new()
	actions.columns = 2
	actions.add_theme_constant_override("h_separation", 6)
	actions.add_theme_constant_override("v_separation", 6)
	actions.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(actions)
	_action_tile(actions, "🎉 جشن همگانی", "۱۲۰ سکه · رضایت +", Callable(self, "_celebrate"))
	_action_tile(actions, "💧 آب‌رسانی", "۱۸۰ سکه · غذا +", Callable(self, "_water_policy"))
	_action_tile(actions, "🏛 دیدار فرمانداران", "وفاداری +", _meet_governors)
	_action_tile(actions, "📚 اصلاحات آموزشی", "۶۰ سکه · دانش +", _education_reform)
	_action_tile(actions, "🛍 رونق بازار", "۸۰ سکه · تجارت +", _market_reform)
	_action_tile(actions, "🤝 شورای بزرگان", "ثبات +", _council_meeting)

	_section("گزارش دربار")
	_panel_start()
	_label("%s  ·  وارث: %s" % [str(data.king), str(data.heir)], 12, TEXT)
	_label("قدرت حکومت %d   |   مالیات %d٪   |   سیاست %s" % [data.army, data.tax_rate, data.policy], 10, MUTED)
	_panel_end()
	_action("مشاهده استان‌ها و نقشه", "مدیریت قلمرو و همسایگان", func(): active_page = "نقشه"; _build_ui())

func _compact_stat(parent: HBoxContainer, title: String, value: String) -> void:
	var card := PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var style := StyleBoxFlat.new()
	style.bg_color = PANEL
	style.border_color = BORDER
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	style.content_margin_left = 5
	style.content_margin_right = 5
	style.content_margin_top = 4
	style.content_margin_bottom = 4
	card.add_theme_stylebox_override("panel", style)
	parent.add_child(card)
	var label := Label.new()
	label.text = title + "  " + value
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 10)
	label.add_theme_color_override("font_color", TEXT)
	card.add_child(label)


func _compact_meter(parent: GridContainer, title: String, value: int) -> void:
	var card := PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var style := StyleBoxFlat.new()
	style.bg_color = PANEL
	style.border_color = BORDER
	style.set_border_width_all(1)
	style.set_corner_radius_all(9)
	style.content_margin_left = 8
	style.content_margin_right = 8
	style.content_margin_top = 5
	style.content_margin_bottom = 5
	card.add_theme_stylebox_override("panel", style)
	parent.add_child(card)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 3)
	card.add_child(column)
	var line := HBoxContainer.new()
	column.add_child(line)
	var name := Label.new()
	name.text = title
	name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name.add_theme_font_size_override("font_size", 10)
	name.add_theme_color_override("font_color", TEXT)
	line.add_child(name)
	var amount := Label.new()
	amount.text = "%d٪" % value
	amount.add_theme_font_size_override("font_size", 10)
	amount.add_theme_color_override("font_color", BLUE)
	line.add_child(amount)
	var progress := ProgressBar.new()
	progress.max_value = 100
	progress.value = clampi(value, 0, 100)
	progress.show_percentage = false
	progress.custom_minimum_size.y = 6
	var fill := StyleBoxFlat.new()
	fill.bg_color = GOLD
	fill.set_corner_radius_all(5)
	progress.add_theme_stylebox_override("fill", fill)
	var track := StyleBoxFlat.new()
	track.bg_color = Color("#E9EDF1")
	track.set_corner_radius_all(5)
	progress.add_theme_stylebox_override("background", track)
	column.add_child(progress)

func _average_provinces() -> int:
	if data.provinces.is_empty():
		return 0
	var total := 0
	for province in data.provinces:
		total += int(province.get("loyalty", 0))
	return int(total / data.provinces.size())

func _action_tile(grid: GridContainer, title: String, detail: String, callback: Callable) -> void:
	var button := Button.new()
	button.text = title + "\n" + detail
	button.custom_minimum_size = Vector2(0, 54)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_font_size_override("font_size", 12)
	button.add_theme_color_override("font_color", TEXT)
	button.alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var style := StyleBoxFlat.new()
	style.bg_color = PANEL
	style.border_color = BORDER
	style.set_border_width_all(1)
	style.set_corner_radius_all(11)
	style.content_margin_left = 5
	style.content_margin_right = 5
	style.content_margin_top = 5
	style.content_margin_bottom = 5
	button.add_theme_stylebox_override("normal", style)
	var hover := style.duplicate()
	hover.bg_color = PANEL_LIGHT
	button.add_theme_stylebox_override("hover", hover)
	button.pressed.connect(callback)
	grid.add_child(button)

func _page_economy() -> void:
	_section("دفتر خزانه")
	_text("مالیات کنونی: %d٪  |  سیاست اقتصادی: %s  |  نیروی سپاه: %d" % [data.tax_rate, data.policy, data.army])
	_action("افزایش مالیات", "درآمد بیشتر، اما فشار بر مردم و بازرگانان", func(): data.tax_rate = mini(25, data.tax_rate + 2); data.happiness = maxi(0, data.happiness - 2); data.factions["کشاورزان"] = maxi(0, data.factions["کشاورزان"] - 3); _log("مالیات به %d درصد افزایش یافت." % data.tax_rate); _refresh())
	_action("کاهش مالیات", "درآمد کمتر و رضایت بیشتر", func(): data.tax_rate = maxi(4, data.tax_rate - 2); data.happiness = mini(100, data.happiness + 3); data.factions["بازرگانان"] = mini(100, data.factions["بازرگانان"] + 3); _log("مالیات به %d درصد کاهش یافت." % data.tax_rate); _refresh())
	_section("سیاست‌های اقتصادی")
	_action("سیاست متعادل", "تعادل میان درآمد و رفاه", func(): _set_policy("متعادل"))
	_action("رونق تجارت", "درآمد بازار بیشتر؛ فشار اقتصادی اندکی بالاتر", func(): _set_policy("تجارت"))
	_action("رفاه مردم", "رضایت بیشتر؛ هزینه سالانه بالاتر", func(): _set_policy("رفاه"))
	_section("ساخت‌وساز و تولید")
	_building_row("مزرعه", "farm", "افزایش تولید غذا", 160)
	_building_row("خانه", "house", "افزایش رشد جمعیت", 190)
	_building_row("بازار", "market", "افزایش درآمد تجارت", 240)
	_building_row("مدرسه", "library", "افزایش دانش و توان اداری", 280)
	_building_row("قنات", "aqueduct", "افزایش بازده مزارع", 320)

func _page_provinces() -> void:
	_section("استان‌های شاهنشاهی")
	_text("استان‌ها جمعیت، وفاداری و منابع ویژه دارند. سرمایه‌گذاری درست، یکپارچگی کشور را تقویت می‌کند.")
	for i in range(data.provinces.size()):
		var province: Dictionary = data.provinces[i]
		_panel_start()
		_label(province.name, 19, GOLD)
		_label("جمعیت: %s هزار نفر  |  منبع: %s" % [_num(province.people), province.resource], 13, TEXT)
		_meter("وفاداری", province.loyalty)
		_label("سطح توسعه: %d" % province.level, 13, MUTED)
		_button("توسعه استان ـ ۲۲۰ سکه", func(): _develop_province(i), PANEL_LIGHT)
		_panel_end()

func _page_court() -> void:
	_section("دربار و وزیران")
	_text("وزیران با مهارت و وفاداری متفاوت بر اداره کشور اثر می‌گذارند. پادشاه می‌تواند برای حفظ اعتماد دربار به آنان پاداش دهد.")
	for i in range(data.advisors.size()):
		var advisor: Dictionary = data.advisors[i]
		_panel_start()
		_label("%s ـ %s" % [advisor.name, advisor.role], 17, GOLD)
		_label("مهارت: %d از ۱۰  |  وفاداری: %d از ۱۰۰" % [advisor.skill, advisor.loyalty], 13, TEXT)
		_button("اعطای پاداش ـ ۵۰ سکه", func(): _reward_advisor(i), PANEL_LIGHT)
		_panel_end()
	_section("دودمان پادشاهی")
	_label("پادشاه %s، %d سال سن دارد. وارث معرفی‌شده: %s" % [data.king, data.age, data.heir], 14, TEXT)
	_action("معرفی رسمی وارث", "ثبت جانشین در سال‌نامه و افزایش اعتبار دودمان", func(): data.prestige += 2; _log("وارث %s رسماً معرفی شد." % data.heir); _refresh())

func _page_history() -> void:
	_section("سال‌نامه شاهنشاهی")
	_text("رویدادهای مهم حکومت در این دفتر ثبت می‌شوند.")
	for i in range(data.history.size() - 1, -1, -1):
		_panel_start()
		_label(str(data.history[i]), 13, TEXT)
		_panel_end()



func _page_character() -> void:
	_section("پروفایل شخصیت")
	_text("این شخصیت، قهرمان داستان توست. هویت، ظاهر و ویژگی‌هایش را انتخاب کن؛ همه تغییرات در بازی ذخیره می‌شوند.")
	_panel_start()
	var portrait = preload("res://Scripts/CharacterPortrait.gd").new()
	portrait.appearance = data.ruler.duplicate(true)
	portrait.custom_minimum_size = Vector2(0, 190)
	portrait.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_current_card.add_child(portrait)
	_label(str(data.ruler.get("name", data.king)), 25, TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	_label("فرمانروای دودمان پارس  •  %d ساله" % data.age, 13, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	_label("ویژگی: %s  |  پوشش: %s" % [str(data.ruler.get("trait", "خردمند")), str(data.ruler.get("clothes", "شنل شاهنشاهی"))], 13, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	_label(str(data.ruler.get("bio", "فرمانروای جوان دودمان پارس.")), 13, TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	_panel_end()
	_section("اطلاعات پروفایل")
	var name_edit := LineEdit.new()
	name_edit.text = str(data.ruler.get("name", data.king))
	name_edit.placeholder_text = "نام شخصیت"
	name_edit.custom_minimum_size.y = 48
	name_edit.alignment = HORIZONTAL_ALIGNMENT_RIGHT
	name_edit.add_theme_color_override("font_color", TEXT)
	body.add_child(name_edit)
	_button("ذخیره نام شخصیت", func(): _set_ruler_name(name_edit.text), GOLD)
	var bio_edit := LineEdit.new()
	bio_edit.text = str(data.ruler.get("bio", ""))
	bio_edit.placeholder_text = "شرح کوتاه شخصیت خودت"
	bio_edit.custom_minimum_size.y = 48
	bio_edit.alignment = HORIZONTAL_ALIGNMENT_RIGHT
	bio_edit.add_theme_color_override("font_color", TEXT)
	body.add_child(bio_edit)
	_button("ذخیره شرح پروفایل", func(): data.ruler.bio = bio_edit.text.strip_edges().substr(0, 90); _refresh(), PANEL_LIGHT)
	_section("سفارشی‌سازی چهره و ظاهر")
	_option_row("نماد پروفایل", "emblem", ["👑", "🦅", "🦁", "🐎", "⚔️", "🌟"])
	_option_row("رنگ مو", "hair", ["مشکی", "قهوه‌ای", "خرمایی", "نقره‌ای", "طلایی"])
	_option_row("مدل مو", "hair_style", ["کوتاه", "موج‌دار", "بلند", "بافته", "فر"])
	_option_row("رنگ چشم", "eyes", ["قهوه‌ای", "سبز", "آبی", "خاکستری"])
	_option_row("رنگ پوست", "skin", ["روشن", "گندمی", "سبزه", "تیره"])
	_option_row("پوشش", "clothes", ["شنل شاهنشاهی", "لباس رسمی", "زره تشریفاتی", "جامه درباری", "لباس ساده"])
	_option_row("اکسسوری", "accessory", ["تاج طلایی", "تاج نقره‌ای", "گردنبند", "گوشواره", "بدون اکسسوری"])
	_option_row("ویژگی شخصیتی", "trait", ["خردمند", "جسور", "دیپلمات", "سخت‌گیر", "مردمی", "بلندپرواز"])
	_section("مشخصات و میراث")
	_stat_line("سن شخصیت", "%d سال" % data.age)
	_stat_line("مدت فرمانروایی", "%d سال" % data.reign)
	_stat_line("وارث دودمان", str(data.heir))
	_meter("اعتبار و شکوه", mini(100, data.prestige))
	_meter("دانش و خرد", mini(100, data.science))
	_meter("محبوبیت", data.happiness)

func _set_ruler_name(value: String) -> void:
	var clean := value.strip_edges()
	if clean.is_empty():
		notice = "نام شخصیت نمی‌تواند خالی باشد."
		_build_ui()
		return
	data.ruler.name = clean.substr(0, 24)
	data.king = data.ruler.name
	_log("نام فرمانروا به %s تغییر یافت." % data.king)
	_refresh()

func _option_row(title: String, key: String, choices: Array) -> void:
	_panel_start()
	_label(title, 14, TEXT)
	var picker := OptionButton.new()
	picker.custom_minimum_size.y = 46
	picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for choice in choices:
		picker.add_item(str(choice))
	var current := choices.find(str(data.ruler.get(key, choices[0])))
	picker.select(maxi(0, current))
	picker.item_selected.connect(func(index: int): data.ruler[key] = choices[index]; _refresh())
	_current_card.add_child(picker)
	_panel_end()

func _cycle_ruler_name() -> void:
	var names := ["آریامهر","اردشیر","آرمان","کوروش","داریوش","بهرام"]
	var idx := names.find(data.ruler.name)
	data.ruler.name = names[(idx + 1) % names.size()]
	data.king = data.ruler.name
	_log("نام فرمانروا به %s تغییر یافت." % data.king)
	_refresh()

func _cycle_hair() -> void:
	var choices := ["مشکی","قهوه‌ای","خرمایی","نقره‌ای"]
	data.ruler.hair = choices[(choices.find(data.ruler.hair) + 1) % choices.size()]
	_refresh()

func _cycle_hair_style() -> void:
	var choices := ["کوتاه","موج‌دار","بلند","بافته"]
	data.ruler.hair_style = choices[(choices.find(data.ruler.hair_style) + 1) % choices.size()]
	_refresh()

func _cycle_clothes() -> void:
	var choices := ["شنل شاهنشاهی","لباس رسمی","زره تشریفاتی","جامه درباری"]
	data.ruler.clothes = choices[(choices.find(data.ruler.clothes) + 1) % choices.size()]
	_refresh()

func _age_ruler() -> void:
	data.age = mini(74, data.age + 1)
	data.ruler.appearance_age = data.age
	_log("سن فرمانروا یک سال افزایش یافت.")
	_refresh()

func _page_family() -> void:
	_section("درخت خاندان و دودمان")
	_text("شجره‌نامه، نسبت اعضای خاندان و جانشینی را دنبال کنید. این بخش برای ثبت تاریخ دودمان و پیوندهای سیاسی طراحی شده است.")
	_panel_start()
	_label("          👑  %s" % data.king, 20, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	_label("                 │", 20, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	_label("       ┌────────┴────────┐", 16, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	_label("   وارث: %s       نیای دودمان" % data.heir, 16, TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	_panel_end()
	for member in data.family:
		_panel_start()
		_label("%s  •  %s" % [member.name, member.role], 17, GOLD)
		_label("سن: %d  |  نسبت ثبت‌شده: %s" % [member.age, member.parent], 13, MUTED)
		_panel_end()
	_section("پیوندهای خاندان")
	_action("ثبت عضو تازه خاندان", "افزودن یک شخصیت تاریخی به شجره‌نامه", _add_family_member)
	_action("تعیین وارث بعدی", "تغییر جانشین رسمی دودمان", _cycle_heir)
	_section("روابط اجتماعی")
	_label("دوستان و همراهان", 17, GOLD)
	for friend in data.friends: _label("✦  " + str(friend), 13, TEXT)
	_label("رقبا و مدعیان", 17, GOLD)
	for rival in data.rivals: _label("◆  " + str(rival), 13, TEXT)
	_label("پیوندهای سیاسی خاندان", 17, GOLD)
	for alliance in data.alliances: _label("◇  " + str(alliance), 13, TEXT)

func _add_family_member() -> void:
	if data.family.size() >= 12:
		notice = "ظرفیت شجره‌نامه این نسخه تکمیل شده است."
		_build_ui()
		return
	var names := ["ماندانا","آرتمیس","خشایار","آرتابان","پریسا","فرهاد","رکسانا","مهرداد"]
	var name: String = names[(data.family.size() - 4) % names.size()]
	data.family.append({"name":name,"role":"عضو خاندان","age":randi_range(16,45),"parent":data.king})
	_log("شخصیت %s به شجره‌نامه افزوده شد." % name)
	_refresh()

func _cycle_heir() -> void:
	var candidates: Array = []
	for member in data.family:
		if member.name != data.king: candidates.append(member.name)
	if candidates.is_empty(): return
	var idx := candidates.find(data.heir)
	data.heir = candidates[(idx + 1) % candidates.size()]
	_log("%s به عنوان وارث رسمی معرفی شد." % data.heir)
	_refresh()

func _page_map() -> void:
	_section("نقشه خاورمیانه و سرزمین‌های پیرامون")
	_text("نمای جغرافیایی شماتیک خاورمیانه؛ استان‌ها و حکومت‌ها از فهرست زیر انتخاب می‌شوند. رنگ طلایی قلمرو شما و رنگ‌های دیگر حکومت‌های مستقل را نشان می‌دهند.")
	var world_map = preload("res://Scripts/WorldMap.gd").new()
	world_map.custom_minimum_size = Vector2(0, 250)
	world_map.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(world_map)
	var map_panel := PanelContainer.new()
	var map_style := StyleBoxFlat.new()
	map_style.bg_color = Color("#142b36")
	map_style.set_corner_radius_all(16)
	map_panel.add_theme_stylebox_override("panel", map_style)
	body.add_child(map_panel)
	var map_col := VBoxContainer.new()
	map_col.add_theme_constant_override("separation", 8)
	map_panel.add_child(map_col)
	var title := Label.new()
	title.text = "نقشه شاهنشاهی پارس  •  سال %d" % data.year
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", GOLD)
	title.add_theme_font_size_override("font_size", 19)
	map_col.add_child(title)
	var map_grid := GridContainer.new()
	map_grid.columns = 2
	map_grid.add_theme_constant_override("h_separation", 8)
	map_grid.add_theme_constant_override("v_separation", 8)
	map_col.add_child(map_grid)
	for i in range(data.provinces.size()):
		var p: Dictionary = data.provinces[i]
		var b := Button.new()
		b.text = "✦  %s\nوفاداری %d٪  •  سطح %d" % [p.name, p.loyalty, p.level]
		b.custom_minimum_size = Vector2(0, 76)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size", 14)
		b.add_theme_color_override("font_color", TEXT)
		var st := StyleBoxFlat.new()
		st.bg_color = Color("#315b50") if p.loyalty >= 70 else Color("#72513a") if p.loyalty >= 45 else Color("#713d42")
		st.set_corner_radius_all(10)
		b.add_theme_stylebox_override("normal", st)
		b.pressed.connect(func(): _select_province(i))
		map_grid.add_child(b)
	_label("مرزهای شاهنشاهی: %d استان  •  وسعت: %d ناحیه" % [data.provinces.size(), data.land], 13, MUTED)
	_action("دیدار با فرمانداران", "تقویت وفاداری همه استان‌ها", _meet_governors)
	_section("حکومت‌های پیرامونی")
	for realm in data.realms:
		_button("%s • %s • قدرت %d" % [realm.name, realm.status, realm.power], func(): data.selected_realm = realm.name; active_page = "فرماندهی"; _build_ui(), PANEL_LIGHT)

func _select_province(index: int) -> void:
	if index < 0 or index >= data.provinces.size(): return
	var p: Dictionary = data.provinces[index]
	notice = "%s | جمعیت %d هزار | منبع %s | وفاداری %d٪ | سطح %d" % [p.name, p.people, p.resource, p.loyalty, p.level]
	_build_ui()


func _page_command() -> void:
	_section("اتاق فرماندهی شاهنشاهی")
	_text("هر حکومت قدرت، روابط و وضعیت سیاسی مستقل دارد. گسترش قلمرو از راه دیپلماسی، اتحاد یا کارزارهای نوبتیِ انتزاعی انجام می‌شود.")
	_stat_line("کارزارهای انجام‌شده", str(data.campaigns))
	for realm in data.realms:
		_panel_start()
		_label("%s • %s" % [realm.name, realm.status], 17, GOLD)
		_label("قدرت: %d | رابطه: %d از ۱۰۰" % [realm.power, realm.relation], 13, MUTED)
		_button("انتخاب حکومت", func(): data.selected_realm = realm.name; _refresh(), PANEL_LIGHT)
		_panel_end()
	var target: Dictionary = _get_selected_realm()
	if not target.is_empty():
		_section("پرونده: " + str(target.name))
		_action("پیشنهاد اتحاد", "مذاکره سیاسی با احتمال پذیرش بر اساس رابطه و اعتبار", _offer_alliance)
		_action("پیشنهاد پیوستن داوطلبانه", "در صورت نفوذ و اعتبار کافی ممکن است بپذیرند", _offer_union)
		_action("آغاز کارزار نوبتی", "نتیجه بر اساس آمادگی کلی، منابع، فناوری و قدرت دو حکومت محاسبه می‌شود.", _resolve_campaign, true)
	_section("سال‌نامه کارزارها")
	for i in range(data.war_log.size() - 1, maxi(-1, data.war_log.size() - 6), -1):
		_label("• " + str(data.war_log[i]), 12, MUTED)

func _get_selected_realm() -> Dictionary:
	for realm in data.realms:
		if realm.name == data.selected_realm: return realm
	return {}

func _campaign_log(message: String) -> void:
	data.war_log.append("سال %d: %s" % [data.year, message])
	if data.war_log.size() > 80: data.war_log.pop_front()

func _offer_alliance() -> void:
	var target := _get_selected_realm()
	if target.is_empty(): return
	if target.status != "مستقل":
		notice = "این حکومت مستقل نیست."
	elif data.gold < 100:
		notice = "۱۰۰ سکه برای اعزام سفیر نیاز است."
	else:
		data.gold -= 100
		if int(target.relation) + int(data.prestige / 3) + randi_range(0,25) >= 70:
			target.status = "هم‌پیمان"
			target.relation = mini(100, int(target.relation) + 18)
			data.alliances.append("پیمان اتحاد با " + str(target.name))
			_campaign_log("پیمان اتحاد با %s امضا شد." % target.name)
		else:
			target.relation = maxi(0, int(target.relation) - 5)
			_campaign_log("پیشنهاد اتحاد به %s پذیرفته نشد." % target.name)
	_refresh()

func _offer_union() -> void:
	var target := _get_selected_realm()
	if target.is_empty(): return
	if target.status != "مستقل":
		notice = "این سرزمین قبلاً تعیین‌تکلیف شده است."
	elif data.gold < 180 or data.prestige < 12:
		notice = "به ۱۸۰ سکه و اعتبار ۱۲ نیاز دارید."
	else:
		data.gold -= 180
		if int(target.relation) + int(data.prestige / 2) + randi_range(0,25) >= 88:
			target.status = "عضو شاهنشاهی"
			data.land += 1
			data.people += 8
			data.prestige += 5
			_campaign_log("%s از راه توافق سیاسی به شاهنشاهی پیوست." % target.name)
		else:
			target.relation = maxi(0, int(target.relation) - 8)
			_campaign_log("مذاکرات پیوستن %s بی‌نتیجه ماند." % target.name)
	_refresh()

func _resolve_campaign() -> void:
	var target := _get_selected_realm()
	if target.is_empty(): return
	if target.status != "مستقل":
		notice = "این حکومت هدف کارزار نیست."
	elif data.gold < 220 or data.food < 50:
		notice = "به ۲۲۰ سکه و ۵۰ واحد غذا نیاز دارید."
	else:
		data.gold -= 220
		data.food -= 50
		data.campaigns += 1
		var readiness := int(data.army) + int(data.prestige / 2) + int(data.science / 5) + randi_range(0,30)
		var resistance := int(target.power) + randi_range(0,30)
		if readiness >= resistance:
			target.status = "عضو شاهنشاهی"
			data.land += 1
			data.people += 6
			data.prestige += 6
			data.stability = maxi(35, data.stability - 4)
			_campaign_log("کارزار نوبتی با %s به پیوستن آن سرزمین انجامید." % target.name)
		else:
			data.stability = maxi(0, data.stability - 5)
			data.happiness = maxi(0, data.happiness - 3)
			_campaign_log("کارزار با %s بدون گسترش قلمرو پایان یافت." % target.name)
	_refresh()

func _page_cities() -> void:
	_section("شهرهای شاهنشاهی")
	_text("شهرها مراکز جمعیت، فرهنگ و درآمد هستند. ارتقای هر شهر ظرفیت اقتصادی و اعتبار تمدن را افزایش می‌دهد.")
	for i in range(data.cities.size()):
		var city: Dictionary = data.cities[i]
		_panel_start()
		_label("🏛  %s" % city.name, 18, GOLD)
		_label("سطح شهر: %d  •  جمعیت: %d هزار" % [city.level, city.population], 13, TEXT)
		_button("گسترش شهر ـ %d سکه" % (250 * city.level), func(): _upgrade_city(i), PANEL_LIGHT)
		_panel_end()
	_action("بنیان‌گذاری شهر تازه ـ ۶۰۰ سکه", "ایجاد مرکز جمعیتی تازه در قلمرو", _found_city)

func _upgrade_city(index: int) -> void:
	if index < 0 or index >= data.cities.size(): return
	var city: Dictionary = data.cities[index]
	var cost: int = 250 * int(city.level)
	if _spend(cost):
		city.level += 1
		city.population += 8
		data.culture += 3
		data.prestige += 2
		_log("شهر %s به سطح %d رسید." % [city.name, city.level])
	_refresh()

func _found_city() -> void:
	if data.cities.size() >= 8:
		notice = "ظرفیت این نسخه برای شهرهای جدید تکمیل شده است."
		_build_ui()
		return
	if _spend(600):
		var names := ["ری", "گرگان", "کرمان", "نیشابور", "یزد", "همدان", "کرمانشاه"]
		var city_name: String = names[(data.cities.size() - 3) % names.size()]
		data.cities.append({"name":city_name,"level":1,"population":8})
		data.prestige += 4
		_log("شهر تازه %s بنیان‌گذاری شد." % city_name)
	_refresh()

func _page_technology() -> void:
	_section("دانشگاه شاهنشاهی")
	_text("با تولید دانش، فناوری‌های تازه را کشف کنید. هر فناوری اثر دائمی بر اقتصاد، رفاه یا اداره قلمرو دارد.")
	_stat_line("دانش ذخیره‌شده", "%d" % data.science)
	var techs: Array = [
		{"id":"irrigation","name":"مهندسی آب و قنات","cost":35,"desc":"افزایش تولید غذا و تاب‌آوری کشاورزی","effect":"food"},
		{"id":"accounting","name":"دیوان‌سالاری و حسابداری","cost":50,"desc":"افزایش درآمد مالیاتی و کارایی خزانه","effect":"gold"},
		{"id":"medicine","name":"دانش پزشکی","cost":65,"desc":"افزایش رشد جمعیت و رضایت عمومی","effect":"people"},
		{"id":"architecture","name":"معماری سنگی","cost":80,"desc":"افزایش شکوه شهرها و فرهنگ","effect":"culture"},
		{"id":"astronomy","name":"ستاره‌شناسی","cost":100,"desc":"افزایش اعتبار علمی و دیپلماتیک","effect":"prestige"}
	]
	for tech in techs:
		var unlocked: bool = data.unlocked_tech.has(tech.id)
		_panel_start()
		_label(("✓  " if unlocked else "◇  ") + tech.name, 17, GOLD if unlocked else TEXT)
		_label(tech.desc, 12, MUTED)
		if unlocked:
			_label("این فناوری کشف شده است.", 12, Color("#8bd6a7"))
		else:
			_button("پژوهش ـ %d دانش" % tech.cost, func(): _research_tech(tech), PANEL_LIGHT)
		_panel_end()

func _research_tech(tech: Dictionary) -> void:
	if data.unlocked_tech.has(tech.id): return
	if data.science < tech.cost:
		notice = "دانش کافی برای این پژوهش ندارید."
		_build_ui()
		return
	data.science -= tech.cost
	data.unlocked_tech.append(tech.id)
	match tech.effect:
		"food": data.buildings.aqueduct += 1
		"gold": data.tax_rate = maxi(4, data.tax_rate - 1); data.prestige += 3
		"people": data.happiness = mini(100, data.happiness + 8); data.people += 10
		"culture": data.culture += 20; data.prestige += 8
		"prestige": data.prestige += 15; data.relations["بابل"] = mini(100, data.relations["بابل"] + 8)
	_log("فناوری «%s» کشف شد." % tech.name)
	_refresh()

func _page_diplomacy() -> void:
	_section("تالار روابط خارجی")
	_text("با همسایگان پیمان ببندید، تجارت کنید و اعتبار شاهنشاهی را افزایش دهید. تصمیم‌ها بر رابطه و خزانه اثر می‌گذارند.")
	for realm in data.relations.keys():
		_panel_start()
		var relation: int = int(data.relations[realm])
		_label("🌐  %s" % realm, 17, GOLD)
		_meter("اعتبار رابطه", relation)
		_button("ارسال هیئت دوستی ـ ۹۰ سکه", func(): _diplomatic_action(realm, "friend"), PANEL_LIGHT)
		_button("پیشنهاد پیمان تجاری ـ ۱۲۰ سکه", func(): _diplomatic_action(realm, "trade"), PANEL_LIGHT)
		_panel_end()
	_section("گزارش دیپلماسی")
	for i in range(data.diplomacy_log.size() - 1, maxi(-1, data.diplomacy_log.size() - 5), -1):
		_label("• " + str(data.diplomacy_log[i]), 12, MUTED)

func _diplomatic_action(realm: String, kind: String) -> void:
	var cost := 90 if kind == "friend" else 120
	if not _spend(cost):
		notice = "خزانه برای اعزام هیئت کافی نیست."
		_build_ui()
		return
	if kind == "friend":
		data.relations[realm] = mini(100, data.relations[realm] + randi_range(8, 14))
		data.prestige += 2
		_add_diplomacy_log("هیئت دوستی به %s اعزام شد." % realm)
	else:
		var chance := int(data.relations[realm]) + randi_range(0, 35)
		if chance >= 65:
			data.relations[realm] = mini(100, data.relations[realm] + 12)
			data.gold += 100
			_add_diplomacy_log("پیمان تجاری با %s امضا شد؛ درآمد بازرگانی دریافت شد." % realm)
		else:
			data.relations[realm] = maxi(0, data.relations[realm] - 4)
			_add_diplomacy_log("مذاکرات تجاری با %s به نتیجه نرسید." % realm)
	_refresh()

func _add_diplomacy_log(message: String) -> void:
	data.diplomacy_log.append("سال %d: %s" % [data.year, message])
	if data.diplomacy_log.size() > 40: data.diplomacy_log.pop_front()

func _stat_line(title: String, value: String) -> void:
	_panel_start()
	_label(title + ": " + value, 15, GOLD)
	_panel_end()

func _education_reform() -> void:
	if _spend(60):
		data.science += 12
		data.factions["دانشمندان"] = mini(100, data.factions["دانشمندان"] + 8)
		data.happiness = mini(100, data.happiness + 2)
		_log("اصلاحات آموزشی در سراسر شاهنشاهی آغاز شد.")
	_refresh()

func _market_reform() -> void:
	if _spend(80):
		data.factions["بازرگانان"] = mini(100, data.factions["بازرگانان"] + 8)
		for realm in data.relations.keys(): data.relations[realm] = mini(100, data.relations[realm] + 2)
		_log("عوارض بازار کاهش یافت و تجارت رونق گرفت.")
	_refresh()

func _council_meeting() -> void:
	data.stability = mini(100, data.stability + 5)
	for province in data.provinces: province.loyalty = mini(100, province.loyalty + 3)
	_log("نشست بزرگان استان‌ها با موفقیت برگزار شد.")
	_refresh()

func _advance_year() -> void:
	var buildings: Dictionary = data.buildings
	var tax_income := int(data.people * data.tax_rate * 0.075)
	var trade_income := int(buildings.market * 55)
	if data.policy == "تجارت":
		trade_income = int(trade_income * 1.6)
	var farm_output := int(buildings.farm * (85 + buildings.aqueduct * 25))
	var food_use := int(data.people * 0.8)
	var wages := int(data.army * 0.8 + buildings.house * 5 + buildings.library * 12 + buildings.barracks * 15 + data.cities.size() * 8)
	if data.policy == "رفاه":
		wages += 55
	data.gold += tax_income + trade_income - wages
	data.food += farm_output - food_use
	data.science += 3 + buildings.library * 9
	data.culture += 1 + buildings.library * 2 + data.cities.size()
	for realm in data.relations.keys():
		if data.relations[realm] >= 75: data.gold += 12
	if data.unlocked_tech.has("irrigation"): data.food += int(farm_output * 0.15)
	if data.unlocked_tech.has("accounting"): data.gold += int(tax_income * 0.12)
	if data.unlocked_tech.has("medicine"): data.people += 2
	data.age += 1
	data.reign += 1
	for member in data.family:
		if member is Dictionary and member.has("age"):
			member.age = int(member.age) + 1
	if randi_range(1, 100) <= 8 and data.family.size() < 12:
		var family_names := ["آرتمیس","خشایار","ماندانا","آرتابان","پریسا","مهرداد"]
		var newborn: String = family_names[randi_range(0, family_names.size() - 1)]
		data.family.append({"name": newborn, "role": "عضو تازه خاندان", "age": 0, "parent": data.king})
		_log("عضو تازه‌ای به خاندان سلطنتی افزوده شد: %s." % newborn)
	if data.food < 0:
		data.food = 0
		data.happiness = maxi(0, data.happiness - 10)
		data.stability = maxi(0, data.stability - 7)
		data.people = maxi(20, data.people - 8)
		_log("قحط و کمبود آذوقه به کشور فشار آورد.")
	else:
		data.food = mini(999999, data.food)
		data.happiness = mini(100, data.happiness + 1)
		data.people += maxi(1, int(data.people * 0.012) + buildings.house)
	if data.gold < 0:
		data.stability = maxi(0, data.stability - 8)
		data.happiness = maxi(0, data.happiness - 5)
		data.gold = 0
		_log("خزانه با کسری بودجه روبه‌رو شد.")
	if data.policy == "رفاه":
		data.happiness = mini(100, data.happiness + 3)
	elif data.policy == "تجارت":
		data.factions["بازرگانان"] = mini(100, data.factions["بازرگانان"] + 2)
	if data.tax_rate >= 20:
		data.factions["کشاورزان"] = maxi(0, data.factions["کشاورزان"] - 3)
		data.factions["مردم"] = maxi(0, data.factions["مردم"] - 2)
	else:
		data.factions["کشاورزان"] = mini(100, data.factions["کشاورزان"] + 1)
	_update_stability()
	for province in data.provinces:
		province.loyalty = clampi(province.loyalty + (1 if data.stability >= 60 else -2), 5, 100)
	for advisor in data.advisors:
		advisor.loyalty = clampi(advisor.loyalty + (1 if data.stability >= 65 else -2), 5, 100)
	if data.age >= 75:
		_succession()
	data.year += 1
	if data.year % 3 == 0:
		data.land += 1
		data.prestige += 2
		_log("یک ناحیه تازه به قلمرو پیوست و شکوه تمدن افزایش یافت.")
	data.level = 1 + int(data.year / 5) + int(data.land / 4) + int(data.unlocked_tech.size() / 2)
	_save_game()
	_build_ui()
	_maybe_event()

func _maybe_event() -> void:
	if randf() > 0.55:
		return
	var events: Array = [
		{"title":"باران بهاری","body":"بارندگی مناسب، امید کشاورزان را افزایش داده است.","choices":[{"text":"جشن برداشت محصول","key":"happiness","value":5},{"text":"ذخیره غله در انبار","key":"food","value":100}]},
		{"title":"پیشنهاد بازرگانان","body":"کاروانی از سرزمین‌های دور پیشنهاد گسترش دادوستد داده است.","choices":[{"text":"پذیرش پیشنهاد","key":"gold","value":120},{"text":"برگزاری نمایشگاه دانش","key":"science","value":10}]},
		{"title":"درخواست دانشمندان","body":"دانشمندان برای گسترش آموزش بودجه می‌خواهند.","choices":[{"text":"پشتیبانی علمی ـ ۷۰ سکه","key":"research","value":1},{"text":"تعویق تصمیم","key":"stability","value":-2}]},
		{"title":"نگرانی کشاورزان","body":"کشاورزان خواهان رسیدگی به مسیرهای آبی هستند.","choices":[{"text":"کمک به کشاورزان ـ ۶۰ سکه","key":"farmers","value":5},{"text":"رسیدگی در سال آینده","key":"stability","value":-3}]},
		{"title":"جشنواره فرهنگی","body":"هنرمندان و استادکاران پیشنهاد برگزاری جشنواره‌ای برای معرفی فرهنگ پارس را داده‌اند.","choices":[{"text":"پشتیبانی از جشنواره","key":"culture","value":12},{"text":"واگذاری به انجمن‌ها","key":"happiness","value":2}]},
		{"title":"خشکسالی منطقه‌ای","body":"بارش در بخشی از قلمرو کمتر از انتظار بوده و ذخایر غذایی اهمیت بیشتری یافته‌اند.","choices":[{"text":"توزیع ذخایر غله","key":"food","value":-45},{"text":"کمک مالی به روستاها","key":"farmers","value":3}]}
	]
	_show_event(events.pick_random())

func _show_event(event: Dictionary) -> void:
	event_window = Window.new()
	event_window.title = event.title
	event_window.size = Vector2i(460, 340)
	event_window.transient = true
	event_window.exclusive = true
	add_child(event_window)
	var column := VBoxContainer.new()
	column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	column.add_theme_constant_override("separation", 9)
	column.add_theme_constant_override("margin_left", 18)
	column.add_theme_constant_override("margin_right", 18)
	column.add_theme_constant_override("margin_top", 18)
	column.add_theme_constant_override("margin_bottom", 18)
	event_window.add_child(column)
	var description := Label.new()
	description.text = event.body
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	description.add_theme_color_override("font_color", TEXT)
	column.add_child(description)
	for choice in event.choices:
		var button := Button.new()
		button.text = choice.text
		button.custom_minimum_size.y = 48
		button.pressed.connect(func(): _choose_event(event, choice); event_window.queue_free())
		column.add_child(button)
	event_window.popup_centered()

func _choose_event(event: Dictionary, choice: Dictionary) -> void:
	match choice.key:
		"happiness": data.happiness = clampi(data.happiness + choice.value, 0, 100)
		"food": data.food += choice.value
		"gold": data.gold += choice.value
		"science": data.science += choice.value
		"culture": data.culture += choice.value
		"stability": data.stability = clampi(data.stability + choice.value, 0, 100)
		"farmers": data.factions["کشاورزان"] = mini(100, data.factions["کشاورزان"] + choice.value); data.gold = maxi(0, data.gold - 60)
		"research": data.science += 15; data.gold = maxi(0, data.gold - 70)
	_log("رویداد «%s»: تصمیم پادشاه ـ %s." % [event.title, choice.text])
	_save_game()
	_build_ui()

func _update_stability() -> void:
	var average := _average_factions()
	data.stability = clampi(int((data.stability * 2 + average) / 3), 0, 100)
	data.happiness = clampi(int((data.happiness * 2 + data.factions["مردم"]) / 3), 0, 100)

func _average_factions() -> int:
	var total := 0
	for key in data.factions:
		total += int(data.factions[key])
	return int(total / max(1, data.factions.size()))

func _celebrate() -> void:
	if _spend(120):
		data.happiness = mini(100, data.happiness + 7)
		data.prestige += 2
		_log("جشن همگانی برگزار شد.")
	_refresh()

func _water_policy() -> void:
	if _spend(180):
		data.buildings.aqueduct += 1
		_log("طرح آب‌رسانی شاهنشاهی آغاز شد.")
	_refresh()

func _meet_governors() -> void:
	for province in data.provinces:
		province.loyalty = mini(100, province.loyalty + 5)
	data.stability = mini(100, data.stability + 3)
	_log("دیدار پادشاه با فرمانداران، وفاداری استان‌ها را افزایش داد.")
	_refresh()

func _develop_province(index: int) -> void:
	if _spend(220):
		var province: Dictionary = data.provinces[index]
		province.level += 1
		province.people += 4
		province.loyalty = mini(100, province.loyalty + 4)
		data.prestige += 2
		_log("استان %s توسعه یافت." % province.name)
	_refresh()

func _reward_advisor(index: int) -> void:
	if _spend(50):
		data.advisors[index].loyalty = mini(100, data.advisors[index].loyalty + 12)
		_log("به %s پاداش داده شد." % data.advisors[index].name)
	_refresh()

func _succession() -> void:
	var old_king: String = data.king
	data.king = data.heir
	data.heir = "شاهزاده جوان"
	data.age = 18
	data.reign = 1
	data.prestige += 5
	data.stability = maxi(20, data.stability - 5)
	_log("پایان دوران %s؛ %s بر تخت شاهی نشست." % [old_king, data.king])

func _set_policy(value: String) -> void:
	data.policy = value
	_log("سیاست اقتصادی حکومت به «%s» تغییر کرد." % value)
	_refresh()

func _building_row(title: String, key: String, detail: String, base_price: int) -> void:
	var count: int = int(data.buildings[key])
	_panel_start()
	_label("%s  |  تعداد: %d" % [title, count], 16, GOLD)
	_label("%s  •  هزینه ارتقا: %s سکه" % [detail, _num(base_price * (count + 1))], 12, MUTED)
	_button("ساخت / ارتقا", func(): _upgrade(key, base_price), PANEL_LIGHT)
	_panel_end()

func _upgrade(key: String, base_price: int) -> void:
	var price: int = base_price * (int(data.buildings[key]) + 1)
	if _spend(price):
		data.buildings[key] += 1
		_log("ساختمان تازه ارتقا یافت: %s." % key)
	_refresh()

func _spend(amount: int) -> bool:
	if data.gold < amount:
		notice = "خزانه برای این فرمان سکه کافی ندارد."
		return false
	data.gold -= amount
	return true

func _spend_action(amount: int, action: Callable) -> void:
	if _spend(amount):
		action.call()
		_refresh()

func _set_tax(value: int) -> void:
	data.tax_rate = clampi(value, 4, 25)
	_refresh()

func _log(message: String) -> void:
	data.history.append("سال %d: %s" % [data.year, message])
	if data.history.size() > 150:
		data.history.pop_front()

func _refresh() -> void:
	_save_game()
	_build_ui()

func _open_support() -> void:
	OS.shell_open("mailto:benyaminrajabizarrin@gmail.com")

func _save_notice() -> void:
	_save_game()
	notice = "بازی با موفقیت روی دستگاه ذخیره شد."
	_build_ui()

func _reset_game() -> void:
	data = _default_data()
	notice = "فرمانروایی تازه‌ای آغاز شد."
	_save_game()
	_build_ui()


func _panel_start() -> void:
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = PANEL
	style.border_color = BORDER
	style.set_border_width_all(1)
	style.set_corner_radius_all(10)
	style.content_margin_left = 9
	style.content_margin_right = 9
	style.content_margin_top = 7
	style.content_margin_bottom = 7
	panel.add_theme_stylebox_override("panel", style)
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 4)
	panel.add_child(column)
	_current_card = column

func _panel_end() -> void:
	_current_card = null


func _section(title: String) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	row.custom_minimum_size.y = 23
	body.add_child(row)
	var marker := ColorRect.new()
	marker.color = GOLD
	marker.custom_minimum_size = Vector2(3, 15)
	row.add_child(marker)
	var heading := Label.new()
	heading.text = title
	heading.add_theme_font_size_override("font_size", 14)
	heading.add_theme_color_override("font_color", BLUE)
	heading.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(heading)

func _text(value: String) -> void:
	_label(value, 12, MUTED)


func _action(title: String, detail: String, callback: Callable, primary := false) -> void:
	_panel_start()
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 7)
	_current_card.add_child(row)
	var action_button := Button.new()
	action_button.text = title
	action_button.custom_minimum_size = Vector2(0, 42)
	action_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	action_button.add_theme_font_size_override("font_size", 12)
	action_button.add_theme_color_override("font_color", BLUE)
	var action_style := StyleBoxFlat.new()
	action_style.bg_color = Color("#EAF0F6") if primary else PANEL_LIGHT
	action_style.border_color = BORDER
	action_style.set_border_width_all(1)
	action_style.set_corner_radius_all(8)
	action_button.add_theme_stylebox_override("normal", action_style)
	action_button.pressed.connect(callback)
	row.add_child(action_button)
	var info := Label.new()
	info.text = detail
	info.custom_minimum_size.x = 100
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	info.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.add_theme_font_size_override("font_size", 10)
	info.add_theme_color_override("font_color", MUTED)
	row.add_child(info)
	_panel_end()


func _meter(title: String, value: int) -> void:
	var container := VBoxContainer.new()
	container.add_theme_constant_override("separation", 2)
	if _current_card != null:
		_current_card.add_child(container)
	else:
		body.add_child(container)
	var label := Label.new()
	label.text = "%s: %d٪" % [title, value]
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	label.add_theme_color_override("font_color", TEXT)
	label.add_theme_font_size_override("font_size", 11)
	container.add_child(label)
	var bar := ProgressBar.new()
	bar.max_value = 100
	bar.value = clampi(value, 0, 100)
	bar.show_percentage = false
	bar.custom_minimum_size.y = 6
	var fill := StyleBoxFlat.new()
	fill.bg_color = GOLD
	fill.set_corner_radius_all(6)
	bar.add_theme_stylebox_override("fill", fill)
	var track := StyleBoxFlat.new()
	track.bg_color = Color("#E9EDF1")
	track.set_corner_radius_all(6)
	bar.add_theme_stylebox_override("background", track)
	container.add_child(bar)

func _stat_card(grid: GridContainer, title: String, value: String) -> void:
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = PANEL
	style.border_color = BORDER
	style.set_border_width_all(1)
	style.set_corner_radius_all(13)
	style.content_margin_left = 9
	style.content_margin_right = 9
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	panel.add_theme_stylebox_override("panel", style)
	panel.custom_minimum_size = Vector2(0, 68)
	var column := VBoxContainer.new()
	panel.add_child(column)
	var heading := Label.new()
	heading.text = title
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	heading.add_theme_color_override("font_color", MUTED)
	heading.add_theme_font_size_override("font_size", 12)
	column.add_child(heading)
	var amount := Label.new()
	amount.text = value
	amount.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	amount.add_theme_color_override("font_color", GOLD)
	amount.add_theme_font_size_override("font_size", 16)
	column.add_child(amount)
	grid.add_child(panel)

func _label(value: String, size: int = 17, color: Color = TEXT, alignment: int = HORIZONTAL_ALIGNMENT_RIGHT) -> void:
	var label := Label.new()
	label.text = value
	label.horizontal_alignment = alignment
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.layout_direction = Control.LAYOUT_DIRECTION_RTL
	if _current_card != null:
		_current_card.add_child(label)
	else:
		body.add_child(label)


func _button(caption: String, action: Callable, color: Color) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(0, 36)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_font_size_override("font_size", 12)
	button.add_theme_color_override("font_color", TEXT)
	button.layout_direction = Control.LAYOUT_DIRECTION_RTL
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = BORDER
	style.set_border_width_all(1)
	style.set_corner_radius_all(9)
	style.content_margin_left = 7
	style.content_margin_right = 7
	style.content_margin_top = 4
	style.content_margin_bottom = 4
	button.add_theme_stylebox_override("normal", style)
	var hover = style.duplicate()
	hover.bg_color = color.lightened(0.07)
	button.add_theme_stylebox_override("hover", hover)
	button.pressed.connect(action)
	if _current_card != null:
		_current_card.add_child(button)
	else:
		body.add_child(button)

func _num(value: int) -> String:
	return str(value)
