extends Control
const SAVE_PATH := "user://تمدن_پارس_ذخیره.json"
const GOLD := Color("#d6ad61")
const PANEL := Color("#182337")
const PANEL_LIGHT := Color("#263955")
const BG := Color("#0c1422")
const MUTED := Color("#aab7c9")
var data: Dictionary = {}
var body: VBoxContainer
var notice := ""

func _ready() -> void:
	randomize()
	_load_game()
	_build_ui()

func _default_data() -> Dictionary:
	return {"year":1,"gold":1200,"people":120,"food":260,"happiness":72,"science":0,"level":1,"land":3,"buildings":{"farm":1,"house":1,"market":0,"library":0,"barracks":0},"research":[],"policy":"متعادل","history":["نخستین آبادی تمدن پارس بنا شد."]}

func _load_game() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
		var loaded = JSON.parse_string(file.get_as_text())
		if loaded is Dictionary:
			data = loaded
	if data.is_empty():
		data = _default_data()
	_save_game()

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
	var scroll := ScrollContainer.new()
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.offset_left = 18
	scroll.offset_top = 18
	scroll.offset_right = -18
	scroll.offset_bottom = -18
	add_child(scroll)
	body = VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 12)
	scroll.add_child(body)
	_label("تمدن پارس",30,GOLD,HORIZONTAL_ALIGNMENT_CENTER)
	_label("سرگذشت یک تمدن؛ از یک آبادی تا یک امپراتوری",14,MUTED,HORIZONTAL_ALIGNMENT_CENTER)
	_stats()
	_section("فرمانروایی")
	_label("سال %s  •  سطح تمدن %s  •  سرزمین‌ها: %s" % [data.year,data.level,data.land],16,GOLD)
	_button("⏳  گذر یک سال",_advance_year,GOLD)
	_button("💾  ذخیره بازی",_save_notice,PANEL_LIGHT)
	_section("ساخت‌وساز")
	_building_row("🌾 مزرعه","farm","غذای بیشتر در هر سال",180)
	_building_row("🏠 خانه","house","ظرفیت جمعیت و رشد بیشتر",220)
	_building_row("🏪 بازار","market","درآمد اقتصادی بیشتر",300)
	_building_row("📚 کتابخانه","library","تولید دانش بیشتر",360)
	_building_row("🛡 پادگان","barracks","افزایش امنیت و رضایت",420)
	_section("پژوهش و دانش")
	_label("دانش ذخیره‌شده: %s" % data.science,16)
	_button("🔬 پژوهش کشاورزی — ۳۰ دانش",func(): _research("کشاورزی",30),PANEL_LIGHT)
	_button("🔬 پژوهش بازرگانی — ۴۵ دانش",func(): _research("بازرگانی",45),PANEL_LIGHT)
	_button("🔬 پژوهش معماری — ۶۰ دانش",func(): _research("معماری",60),PANEL_LIGHT)
	_section("سیاست‌های حکومتی")
	_button("سیاست اقتصادی: متعادل",func(): _set_policy("متعادل"),PANEL_LIGHT)
	_button("سیاست اقتصادی: رونق تجارت",func(): _set_policy("تجارت"),PANEL_LIGHT)
	_button("سیاست اقتصادی: رفاه مردم",func(): _set_policy("رفاه"),PANEL_LIGHT)
	_section("سال‌نامه تمدن")
	_label("سیاست کنونی: %s" % data.policy,15,GOLD)
	for entry in data.history.slice(maxi(0,data.history.size()-5)):
		_label("• "+str(entry),13,MUTED)
	if notice != "":
		_label(notice,15,GOLD,HORIZONTAL_ALIGNMENT_CENTER)
	_button("آغاز دوباره تمدن",_reset_game,Color("#633b43"))
	_label("نسخه نخست • کاملاً آفلاین • ذخیره روی دستگاه",12,MUTED,HORIZONTAL_ALIGNMENT_CENTER)
	_save_game()

func _label(value:String,size:int=17,color:Color=Color.WHITE,alignment:int=HORIZONTAL_ALIGNMENT_RIGHT)->void:
	var label:=Label.new()
	label.text=value
	label.horizontal_alignment=alignment
	label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size",size)
	label.add_theme_color_override("font_color",color)
	label.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	body.add_child(label)

func _section(title:String)->void:
	var line:=HSeparator.new()
	line.add_theme_color_override("color",GOLD)
	body.add_child(line)
	_label(title,21,GOLD)

func _button(caption:String,action:Callable,color:Color)->void:
	var button:=Button.new()
	button.text=caption
	button.custom_minimum_size=Vector2(0,56)
	button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	button.add_theme_font_size_override("font_size",16)
	var style:=StyleBoxFlat.new()
	style.bg_color=color
	style.corner_radius_top_left=12
	style.corner_radius_top_right=12
	style.corner_radius_bottom_left=12
	style.corner_radius_bottom_right=12
	style.content_margin_left=12
	style.content_margin_right=12
	style.content_margin_top=9
	style.content_margin_bottom=9
	button.add_theme_stylebox_override("normal",style)
	var hover=style.duplicate()
	hover.bg_color=color.lightened(0.12)
	button.add_theme_stylebox_override("hover",hover)
	button.pressed.connect(action)
	body.add_child(button)

func _stats()->void:
	_section("وضعیت سرزمین")
	var grid:=GridContainer.new()
	grid.columns=2
	grid.add_theme_constant_override("h_separation",9)
	grid.add_theme_constant_override("v_separation",9)
	grid.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	body.add_child(grid)
	_stat_card(grid,"خزانه","🪙 %s سکه" % _num(data.gold))
	_stat_card(grid,"جمعیت","👥 %s نفر" % _num(data.people))
	_stat_card(grid,"ذخیره غذا","🌾 %s واحد" % _num(data.food))
	_stat_card(grid,"رضایت","😊 %s از ۱۰۰" % _num(data.happiness))
	_stat_card(grid,"دانش","📜 %s" % _num(data.science))
	_stat_card(grid,"قلمرو","🗺 %s قطعه" % _num(data.land))

func _stat_card(grid:GridContainer,title:String,value:String)->void:
	var panel:=PanelContainer.new()
	var style:=StyleBoxFlat.new()
	style.bg_color=PANEL
	style.corner_radius_top_left=12
	style.corner_radius_top_right=12
	style.corner_radius_bottom_left=12
	style.corner_radius_bottom_right=12
	style.content_margin_left=10
	style.content_margin_right=10
	style.content_margin_top=10
	style.content_margin_bottom=10
	panel.add_theme_stylebox_override("panel",style)
	panel.custom_minimum_size=Vector2(0,75)
	var column:=VBoxContainer.new()
	panel.add_child(column)
	var heading:=Label.new()
	heading.text=title
	heading.add_theme_color_override("font_color",MUTED)
	heading.add_theme_font_size_override("font_size",13)
	column.add_child(heading)
	var amount:=Label.new()
	amount.text=value
	amount.add_theme_color_override("font_color",GOLD)
	amount.add_theme_font_size_override("font_size",16)
	column.add_child(amount)
	grid.add_child(panel)

func _building_row(title:String,key:String,detail:String,base_price:int)->void:
	var count:int=int(data.buildings.get(key,0))
	_label("%s  |  سطح %d" % [title,count],16)
	_label("%s  •  هزینه ارتقا: %s سکه" % [detail,_num(base_price*(count+1))],12,MUTED)
	_button("ساخت / ارتقا",func(): _upgrade(key,base_price),PANEL_LIGHT)

func _upgrade(key:String,base_price:int)->void:
	var price:int=base_price*(int(data.buildings[key])+1)
	if int(data.gold)<price:
		notice="سکه کافی در خزانه نیست."
	else:
		data.gold-=price
		data.buildings[key]+=1
		notice="ساختمان با موفقیت ارتقا یافت."
	_save_game()
	_build_ui()

func _advance_year()->void:
	var buildings:Dictionary=data.buildings
	data.food+=int(buildings.farm)*90
	var tax:int=int(data.people)*(2 if data.policy=="تجارت" else 1)
	var upkeep:int=int(buildings.house)*12+int(buildings.barracks)*20+int(buildings.library)*10
	data.gold+=tax+int(buildings.market)*75-upkeep
	data.science+=int(buildings.library)*12+4
	if int(data.food)>=int(data.people)*2:
		data.food-=int(data.people)*2
		data.people+=maxi(1,int(buildings.house)*3)
		data.happiness=mini(100,int(data.happiness)+2)
	else:
		data.happiness=maxi(0,int(data.happiness)-8)
		data.people=maxi(20,int(data.people)-5)
	if data.policy=="رفاه":
		data.happiness=mini(100,int(data.happiness)+4)
		data.gold-=35
	if int(data.year)%3==0:
		data.gold+=80
		data.land+=1
		data.history.append("گسترش قلمرو: یک قطعه زمین تازه به سرزمین پیوست.")
	if randf()<0.35:
		var events:Array=[["باران بهاری","باران مناسب، برداشت کشاورزی را تقویت کرد.","food",45],["بازرگانان تازه‌وارد","کاروان‌های بازرگانی به شهر رسیدند.","gold",90],["جشن مردمی","جشن سالانه رضایت مردم را بالا برد.","happiness",5],["پیشرفت علمی","اندیشمندان دستاورد تازه‌ای ثبت کردند.","science",12]]
		var event:Array=events.pick_random()
		var key:String=str(event[2])
		if key=="happiness":
			data.happiness=mini(100,int(data.happiness)+int(event[3]))
		else:
			data[key]+=int(event[3])
		data.history.append("%s: %s" % [event[0],event[1]])
	data.year+=1
	data.level=1+int(data.year/5)+int(data.land/4)
	notice="سال تازه آغاز شد؛ درآمد، غذا و جمعیت محاسبه شدند."
	_save_game()
	_build_ui()

func _research(name:String,cost:int)->void:
	if data.research.has(name):
		notice="این فناوری قبلاً پژوهش شده است."
	elif int(data.science)<cost:
		notice="دانش کافی برای این پژوهش ندارید."
	else:
		data.science-=cost
		data.research.append(name)
		if name=="کشاورزی":
			data.buildings.farm+=1
		elif name=="بازرگانی":
			data.buildings.market+=1
		else:
			data.buildings.library+=1
		notice="پژوهش %s کامل شد و ساختمان مرتبط ارتقا یافت." % name
	_save_game()
	_build_ui()

func _set_policy(value:String)->void:
	data.policy=value
	notice="سیاست حکومت به «%s» تغییر کرد." % value
	_save_game()
	_build_ui()

func _save_notice()->void:
	_save_game()
	notice="بازی روی دستگاه ذخیره شد."
	_build_ui()

func _reset_game()->void:
	data=_default_data()
	notice="تمدن تازه‌ای آغاز شد."
	_save_game()
	_build_ui()

func _num(value:int)->String:
	return str(value)
