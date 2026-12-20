class_name VNStoryData
extends RefCounted

# 角色立繪資源映射（美術出圖後直接放入 assets/images/ 即可自動替換佔位卡）
const PORTRAITS := {
	"player_think": {"name": "旅人（你）", "path": "res://assets/images/char_player_think.png"},
	"linmo_calm": {"name": "林默娘", "path": "res://assets/images/char_linmo_calm.png"},
	"linmo_sad": {"name": "林默娘", "path": "res://assets/images/char_linmo_sad.png"},
	"scroll": {"name": "引路殘卷", "path": "res://assets/images/char_scroll.png"}
}

# 全 16 卷圖像小說劇本資料（每個 scene_id 對應一段分鏡對白序列）
const SCENES := {
	"intro_puzzle": [
		{
			"bg": "res://assets/images/mg_bg.jpg",
			"camera": "zoom_in_slow",
			"veil": 0.38,
			"speaker": "",
			"text": "暮色漸沉，媽閣山麓的海風裹著淡淡香火氣息拂面而來。"
		},
		{
			"right": {"id": "player_think", "expr": "思索"},
			"focus": "right",
			"speaker": "旅人（你）",
			"text": "「這封泛黃的古信，究竟是誰留下的？信中提到的[color=#8b2635][b]閩南字謎[/b][/color]，似乎指向這座古廟的守護神……」"
		},
		{
			"left": {"id": "scroll", "expr": "微光"},
			"focus": "left",
			"shake": 6.0,
			"sfx": "chime",
			"speaker": "引路殘卷",
			"text": "欲啟時空之門，必先破此字謎之煉。請靜心觀字，寫下謎底。"
		}
	],
	"after_puzzle": [
		{
			"bg": "res://assets/images/1.jpg",
			"camera": "zoom_in_slow",
			"veil": 0.45,
			"left": {"id": "linmo_calm", "expr": "慈悲"},
			"right": "clear",
			"focus": "left",
			"sfx": "bell",
			"speaker": "娘媽神念",
			"text": "「能解此字謎者，與鏡海有緣。吾名[color=#8b2635][b]娘媽[/b][/color]，亦即護佑這片海岸千百年的媽祖。」"
		}
	],
	"before_map": [
		{
			"bg": "res://assets/images/mg_bg.jpg",
			"camera": "pan_right",
			"veil": 0.42,
			"right": {"id": "player_think", "expr": "凝望"},
			"left": "clear",
			"focus": "right",
			"speaker": "旅人（你）",
			"text": "「紙卷上的羅盤開始微弱發光，看來必須依著輿圖指引，前往[color=#8b2635][b]澳門媽閣廟[/b][/color]大門坐標點。」"
		}
	],
	"linmo_story": [
		{
			"bg": "res://assets/images/4.jpg",
			"camera": "zoom_in_slow",
			"veil": 0.35,
			"left": {"id": "linmo_calm", "expr": "追憶"},
			"right": "clear",
			"focus": "left",
			"sfx": "chime",
			"speaker": "林默娘",
			"text": "「我本名[color=#8b2635][b]林默[/b][/color]，是唐代『九牧林氏』的後裔。從出生到滿月，我從未啼哭，父母便為我取名『默』，小名『默娘』。」"
		},
		{
			"bg": "res://assets/images/5.jpg",
			"camera": "pan_left",
			"veil": 0.35,
			"speaker": "林默娘",
			"text": "「我自幼能預知天象風暴，提前警醒鄉親；亦精通草藥，常為沿海漁民免費診治。」"
		},
		{
			"bg": "res://assets/images/6.jpg",
			"camera": "zoom_out_slow",
			"veil": 0.35,
			"speaker": "林默娘",
			"text": "「後來皇帝聽聞我的事蹟，親賜封號……如今那二字就刻在其中一座石殿的匾額上。找到它，便能觸及歷史中的真相。」"
		}
	],
	"before_hongren_riddle": [
		{
			"bg": "res://assets/images/mg_bg.jpg",
			"camera": "pan_right",
			"veil": 0.45,
			"left": {"id": "scroll", "expr": "秘語"},
			"focus": "left",
			"speaker": "引路殘卷",
			"text": "「古廟第一立濠江，殿外寶瓶鎮四方……」往神山第一殿背後的山坡尋去吧，答案就刻在石殿匾額之上。"
		}
	],
	"before_page14": [
		{
			"bg": "res://assets/images/mg_bg.jpg",
			"camera": "zoom_in_slow",
			"veil": 0.48,
			"left": {"id": "linmo_sad", "expr": "輕嘆"},
			"focus": "left",
			"sfx": "bell",
			"speaker": "林默娘",
			"text": "「海上的守護只是起點。沿壁而上，唯見硃砂寒紅——補齊沿途四處摩崖實景的殘詩，大士的山門方為你敞開。」"
		}
	],
	"before_page15": [
		{
			"bg": "res://assets/images/mg_bg.jpg",
			"camera": "zoom_out_slow",
			"veil": 0.42,
			"right": {"id": "player_think", "expr": "登頂"},
			"left": "clear",
			"focus": "right",
			"sfx": "chime",
			"speaker": "旅人（你）",
			"text": "「終於登上頂層觀音閣。香煙裊裊之中，案前靜靜立著一座[color=#8b2635][b]觀音靈籤[/b][/color]籤筒……」"
		}
	],
	"before_page16": [
		{
			"bg": "res://assets/images/mg_bg.jpg",
			"camera": "zoom_in_slow",
			"veil": 0.46,
			"right": {"id": "player_think", "expr": "合十"},
			"focus": "right",
			"sfx": "muyu",
			"speaker": "旅人（你）",
			"text": "「陽世古船已『利涉大川』，如今步入[color=#8b2635][b]正覺禪林[/b][/color]，只見主殿神龕莊嚴肅穆，案前留有一份古老的功德委託。」"
		}
	],
	"ending_reward": [
		{
			"bg": "res://assets/images/8.jpg",
			"camera": "zoom_in_slow",
			"veil": 0.35,
			"left": {"id": "linmo_calm", "expr": "微笑"},
			"focus": "left",
			"sfx": "qing",
			"speaker": "林默娘",
			"text": "「十六卷因果已然圓滿。願鏡海清波常伴你同行，這份[color=#8b2635][b]通關文牒[/b][/color]與畫卷相冊，便留作此行紀念吧。」"
		}
	]
}
