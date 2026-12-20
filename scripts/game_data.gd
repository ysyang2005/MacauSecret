class_name GameData
extends RefCounted

const TEMPLE_NAME := "澳門媽閣廟"
const TEMPLE_LNG := 113.537233
const TEMPLE_LAT := 22.186357
const PURCHASE_URL := "https://xhslink.cn/o/2dComHaqT4L"
const FULL_VERSION_CODES := ["MGM"]

const P14_LEVELS := [
	{
		"id": 1,
		"poem": "穿過隱形之【 ？ 】\n踏上洗心之路",
		"valid": ["圓門", "圆门", "圓月", "圆月"],
		"hints": [
			"①【初窺】：此物非方非正，位於弘仁殿之右側。",
			"②【漸晰】：古人以其形狀寓意天圓地方、和諧圓滿。",
			"③【明示】：一道花崗岩砌成的圓門，穿過它即為登山起點。"
		],
		"title": "【古蹟考 · 圓月山門】",
		"content": "弘仁殿右側的石製圓拱門，是媽閣廟依山築殿的巧妙空間轉換。在嶺南古典建築中，此門又稱「月洞門」，既是視覺的框景，也寓意穿過此門便告別俗世塵囂，步入佛門清淨靈山。",
		"compass": ""
	},
	{
		"id": 2,
		"poem": "萬緣放下\n方登【 ？ ？ 】",
		"valid": ["覺路", "觉路"],
		"hints": [
			"①【初窺】：這條路並非凡塵公路，而是指向靈魂頓悟的石階。",
			"②【漸晰】：上登的陡峭山路前，有兩個巨大的紅色連貫題字。",
			"③【明示】：石壁上刻有硃砂紅字「〇路」，意指通往覺悟、佛法的道路。"
		],
		"title": "【古蹟考 · 摩崖覺路】",
		"content": "「覺路」二字赫然鐫刻在登山陡峭的垂直岩壁上，字跡蒼勁，塗有硃砂寒紅。佛教語境中「覺路」即佛法之途，此處設計精妙，警告登山朝聖者必須放下心中執念雜欲，方能攀登此路。",
		"compass": "❖ 請注意：接下來請沿順時針方向旋轉轉向，繼續向上尋找終點！"
	},
	{
		"id": 3,
		"poem": "大士座前\n終見【 ？ ？ 】",
		"valid": ["名巖", "名岩", "巖名", "岩名"],
		"hints": [
			"①【初窺】：終點將至，大士閣旁有一座威嚴的巨型山巖。",
			"②【漸晰】：這兩字代表此處乃是一座名聲顯赫、充滿靈氣的摩崖石巖。",
			"③【明示】：登上頂層觀音閣，左側巨石上刻有清代名將張玉堂所書的題刻。"
		],
		"title": "【古蹟考 · 名巖題刻】",
		"content": "抵達媽閣山頂層觀音閣，最醒目的便是巨石上的「名巖」刻字。這是清代名將張玉堂（曾駐守大鵬總兵）遊歷至此所題。大士坐鎮名巖之上，居高臨下，俯瞰著整個澳門半島與伶仃洋的變遷。",
		"compass": ""
	},
	{
		"id": 4,
		"poem": "【 ？ ？ 】二字石上題\n萬波皆入覺海間",
		"valid": ["海覺", "海觉"],
		"hints": [
			"①【初窺】：順時針方向下山回到右側，後山坡的巨巖之間，藏著全廟最古老的題字。",
			"②【漸晰】：這兩字不寫海面，而以「覺」喻悟——觀海而覺，如佛理之海。",
			"③【明示】：巨石上刻有「〇覺」二字，為清乾隆三年（1738）林國垣所題，其旁另有全廟最大的字「太乙」。"
		],
		"title": "【古蹟考 · 海覺古石】",
		"content": "「海覺」二字題於媽閣廟後山坡的巨石（海覺石）上，為清乾隆三年（1738）林國垣所書，是媽閣廟現存最古老的題字石刻。石下原刻媽閣「第一詩」〈水碧沙明遠映鮮〉，嘉慶五年（1800）築牆護廟後於他石重勒；石上另有清道光八年（1828）李謙堂所題、全廟最大的字「太乙」。以海喻覺、觀濤悟澄，正合「萬波皆入覺海」之意。",
		"compass": ""
	}
]

const P15_POEM := [
	"大士慈悲同放眼",
	"靈山面海護萬舟",
	"憑欄莫向雲中覓",
	"香煙散處看扁舟"
]

const GALLERY_ITEMS := [
	{
		"path": "res://assets/images/hist_1844_ama_1.jpg",
		"fallback": "res://assets/images/3.png",
		"title": "一八四四年・媽祖閣",
		"caption": "1844年 · 法國旅人于勒拍下澳門媽祖閣（中國最早的照片之一）"
	},
	{
		"path": "res://assets/images/hist_1844_ama_2.jpg",
		"fallback": "res://assets/images/1.jpg",
		"title": "一八四四年・石殿遠眺",
		"caption": "1844年 · 于勒以早期光影技法紀錄清代道光年間媽閣廟貌"
	},
	{
		"path": "res://assets/images/hist_1870_thomson.jpg",
		"fallback": "res://assets/images/p14_1_yuanmen.png",
		"title": "一八七〇年・媽閣古道",
		"caption": "約1868至1872年 · 英國紀實名家約翰留影媽閣山門石階"
	},
	{
		"path": "res://assets/images/hist_1880_afong.jpg",
		"fallback": "res://assets/images/p14_2_juelu.png",
		"title": "清末・媽閣廟全景",
		"caption": "19世紀末 · 華人名家阿芳拍下媽閣廟與內港海濱"
	},
	{
		"path": "res://assets/images/hist_1900_white.jpg",
		"fallback": "res://assets/images/p14_4_haijue.png",
		"title": "一九〇〇年・百年香火",
		"caption": "約1900年 · H.C. White 紀錄二十世紀初媽閣廟石門與參拜景觀"
	}
]

static func format_chinese_date(dt: Dictionary) -> String:
	var cnd := ["〇", "一", "二", "三", "四", "五", "六", "七", "八", "九"]
	var y_str := str(dt.get("year", 2026))
	var ry := ""
	for i in range(y_str.length()):
		ry += cnd[int(y_str[i])]
	return "%s年%s月%s日" % [ry, _num_to_cn(int(dt.get("month", 1)), cnd), _num_to_cn(int(dt.get("day", 1)), cnd)]

static func _num_to_cn(n: int, cnd: Array) -> String:
	if n <= 10:
		return "十" if n == 10 else cnd[n]
	if n < 20:
		return "十" + (cnd[n % 10] if n % 10 != 0 else "")
	return cnd[int(float(n) / 10.0)] + "十" + (cnd[n % 10] if n % 10 != 0 else "")
