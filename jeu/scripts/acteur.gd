class_name Acteur extends RefCounted
## Jeu d'acteur : une suite de poses que des ressorts rejoignent. Chaque geste part de la pose en cours, rien ne saute.
enum { TX, TY, TZ, LX, LZ, RX, RZ, CX, CY, CZ, SQ, AV, QU, CA, N }
## tête (oui, non, penchée), bras gauche et droit (levé devant, écarté), corps (penché, tourné, incliné), étirement, avancée, queue, cachette
const FORCE := [13.0, 12.0, 10.0, 13.0, 12.0, 13.0, 12.0, 9.0, 8.0, 8.0, 15.0, 8.0, 7.0, 9.0]
const FREIN := [0.62, 0.72, 0.70, 0.55, 0.60, 0.55, 0.60, 0.68, 0.75, 0.70, 0.42, 0.80, 0.60, 0.72]
## chaque geste : poses [durée, pose] ; "b" : reprend à cette pose tant que la réplique dure ; "s" : sauts [instant, élan]
const G := {
	"salue":
	{
		"p":
		[
			[0.30, {RX: 2.5, RZ: 0.55, TZ: 0.12, SQ: 0.03}],
			[0.17, {RX: 2.5, RZ: 0.12, TZ: 0.10}],
			[0.17, {RX: 2.5, RZ: 0.70, TZ: 0.12}],
			[0.17, {RX: 2.5, RZ: 0.12, TZ: 0.10}],
			[0.17, {RX: 2.4, RZ: 0.70, TZ: 0.10}]
		]
	},
	"montre":
	{
		"p":
		[[0.16, {RX: 0.5, CX: -0.06}], [1.5, {RX: 1.62, RZ: 0.05, CX: 0.10, TZ: -0.06}], [0.6, {RX: 1.35, RZ: 0.10, CX: 0.04}]]
	},
	"montre_haut":
	{
		"p":
		[[0.16, {RX: 0.6, SQ: -0.03}], [1.3, {RX: 2.75, RZ: 0.10, TX: -0.42, SQ: 0.05}], [0.5, {RX: 2.2, RZ: 0.15, TX: -0.10}]]
	},
	"montre_bas":
	{
		"p":
		[
			[0.2, {RX: 0.9, TX: 0.1}],
			[0.35, {RX: 0.55, RZ: 0.12, TX: 0.42, CX: 0.16}],
			[0.3, {RX: 0.85, RZ: 0.12, TX: 0.36, CX: 0.12}],
			[0.8, {RX: 0.5, RZ: 0.12, TX: 0.30, CX: 0.14}]
		]
	},
	"montre_objet":
	{
		"p":
		[
			[0.18, {LX: 0.2, RX: 0.2, SQ: -0.05}],
			[1.5, {LX: 1.45, RX: 1.45, LZ: -0.10, RZ: -0.10, CX: 0.08, AV: 0.06, SQ: 0.03, QU: 1.0}]
		]
	},
	"hausse":
	{
		"p":
		[
			[0.75, {LX: 0.55, RX: 0.55, LZ: 0.75, RZ: 0.75, TZ: 0.22, SQ: 0.05}],
			[0.3, {LX: 0.2, RX: 0.2, LZ: 0.25, RZ: 0.25, TZ: 0.10}]
		]
	},
	"balaie":
	{
		"b": 0,
		"p":
		[
			[0.42, {RX: 0.95, LX: 1.25, RZ: 0.30, LZ: -0.20, CX: 0.16, CY: 0.32, TX: 0.12}],
			[0.46, {RX: 1.05, LX: 1.10, RZ: -0.10, LZ: 0.05, CX: 0.18, CY: -0.30, TX: 0.12}]
		]
	},
	"arrose":
	{
		"b": 1,
		"p":
		[
			[0.4, {RX: 0.7, CX: 0.05}],
			[1.3, {RX: 1.15, RZ: 0.12, CX: 0.20, TX: 0.24, CY: 0.16}],
			[1.3, {RX: 1.10, RZ: 0.02, CX: 0.18, TX: 0.22, CY: -0.18}]
		]
	},
	"peche":
	{
		"b": 0,
		"p":
		[
			[2.4, {RX: 1.15, LX: 1.0, LZ: -0.25, TX: 0.10}],
			[1.8, {RX: 1.08, LX: 0.95, LZ: -0.25, TX: 0.14, TZ: 0.10}],
			[0.16, {RX: 1.7, LX: 1.5, CX: -0.16, SQ: 0.05, TX: -0.10}],
			[0.5, {RX: 1.45, LX: 1.3, CX: -0.08}]
		]
	},
	"tricote":
	{
		"b": 0,
		"p":
		[
			[0.24, {RX: 1.12, LX: 1.02, RZ: -0.24, LZ: -0.14, TX: 0.26}],
			[0.24, {RX: 1.00, LX: 1.14, RZ: -0.14, LZ: -0.24, TX: 0.28, TZ: 0.04}]
		]
	},
	"longue_vue":
	{
		"b": 0,
		"p":
		[
			[1.6, {RX: 1.95, LX: 1.75, RZ: -0.22, LZ: -0.20, CY: 0.30, TX: -0.06, TZ: 0.05}],
			[1.6, {RX: 1.95, LX: 1.75, RZ: -0.22, LZ: -0.20, CY: -0.25, TX: -0.08, TZ: 0.05}]
		]
	},
	"boit":
	{
		"b": 0,
		"p":
		[
			[1.6, {RX: 1.0, RZ: -0.10}],
			[0.9, {RX: 2.05, RZ: -0.32, TX: -0.20}],
			[0.5, {RX: 1.2, RZ: -0.10, SQ: 0.04, TX: 0.04}],
			[1.2, {RX: 0.95, RZ: -0.08, TZ: 0.10}]
		]
	},
	"calin":
	{
		"b": 1,
		"p":
		[
			[0.25, {LX: 1.0, RX: 1.0, LZ: 0.55, RZ: 0.55, SQ: 0.03}],
			[0.9, {LX: 1.45, RX: 1.45, LZ: -0.24, RZ: -0.24, CX: 0.16, TZ: 0.20, TX: 0.12, QU: 1.0}],
			[0.9, {LX: 1.40, RX: 1.50, LZ: -0.20, RZ: -0.28, CX: 0.14, CZ: 0.07, TZ: 0.24, TX: 0.10, QU: 1.0}]
		]
	},
	"calin_fort":
	{
		"b": 1,
		"p":
		[
			[0.22, {LX: 1.1, RX: 1.1, LZ: 0.8, RZ: 0.8, SQ: 0.07, CX: -0.08}],
			[0.35, {LX: 1.5, RX: 1.5, LZ: -0.34, RZ: -0.34, CX: 0.24, CZ: 0.13, TZ: 0.22, SQ: -0.05, QU: 1.4}],
			[0.35, {LX: 1.5, RX: 1.5, LZ: -0.34, RZ: -0.34, CX: 0.24, CZ: -0.13, TZ: 0.22, SQ: 0.03, QU: 1.4}]
		]
	},
	"calin_raide":
	{
		"b": 2,
		"p":
		[
			[0.75, {LX: 0.7, RX: 0.7, LZ: 0.70, RZ: 0.70, TX: -0.22, SQ: 0.06, CX: -0.06}],
			[0.30, {LX: 0.8, RX: 1.25, LZ: 0.50, RZ: -0.10, TX: -0.05, TY: 0.25}],
			[0.17, {LX: 0.8, RX: 1.50, LZ: 0.40, RZ: -0.24, TX: 0.08, TZ: 0.12}],
			[0.17, {LX: 0.8, RX: 1.25, LZ: 0.40, RZ: -0.10, TX: 0.06, TZ: 0.14}]
		]
	},
	"calin_saute":
	{
		"b": 1,
		"s": [[0.05, 1.9]],
		"p":
		[
			[0.25, {LX: 2.2, RX: 2.2, LZ: 0.5, RZ: 0.5, SQ: 0.08, QU: 2.0}],
			[0.32, {LX: 1.65, RX: 1.65, LZ: -0.30, RZ: -0.30, CX: 0.16, TZ: 0.22, CZ: 0.10, QU: 2.0}],
			[0.32, {LX: 1.65, RX: 1.65, LZ: -0.30, RZ: -0.30, CX: 0.16, TZ: 0.22, CZ: -0.10, QU: 2.0}]
		]
	},
	"parapluie":
	{"b": 0, "p": [[1.6, {RX: 1.45, RZ: -0.12, TZ: 0.05, TX: -0.04}], [1.4, {RX: 1.40, RZ: -0.10, TZ: -0.04, TX: -0.14}]]},
	"hume": {"p": [[0.9, {TX: -0.30, CX: -0.08, SQ: 0.06, LZ: 0.2, RZ: 0.2}], [0.9, {TX: 0.05, SQ: -0.02, TZ: 0.14, QU: 0.8}]]},
	"baille":
	{
		"p":
		[
			[0.5, {SQ: 0.05, TX: -0.22, RX: 1.0}],
			[1.1, {TX: -0.36, RX: 2.15, RZ: -0.28, SQ: 0.09, CX: -0.08}],
			[0.6, {TX: 0.18, SQ: -0.04, RX: 0.4}]
		]
	},
	"etire":
	{
		"p":
		[
			[0.3, {SQ: -0.06}],
			[1.0, {LX: 2.9, RX: 2.9, LZ: 0.35, RZ: 0.35, SQ: 0.12, TX: -0.22, CZ: 0.10}],
			[0.8, {LX: 2.7, RX: 2.7, LZ: 0.6, RZ: 0.6, SQ: 0.10, TX: -0.15, CZ: -0.12}],
			[0.4, {SQ: -0.03}]
		]
	},
	"toque":
	{
		"p":
		[
			[0.16, {RX: 1.9, CX: 0.06}],
			[0.10, {RX: 1.45, CX: 0.12}],
			[0.13, {RX: 1.9, CX: 0.06}],
			[0.10, {RX: 1.45, CX: 0.12}],
			[0.13, {RX: 1.9, CX: 0.06}],
			[0.10, {RX: 1.45, CX: 0.12}],
			[0.4, {RX: 0.5}]
		]
	},
	"applaudit":
	{
		# --- les métiers et les loisirs : la main principale est à droite, le miroir se fait tout seul
		"b": 0,
		"p":
		[
			[0.13, {LX: 1.5, RX: 1.5, LZ: 0.30, RZ: 0.30, TX: -0.06, QU: 1.2}],
			[0.11, {LX: 1.5, RX: 1.5, LZ: -0.28, RZ: -0.28, SQ: 0.03, QU: 1.2}]
		]
	},
	"danse_twist":
	{
		"b": 0,
		"p":
		[
			[0.30, {CY: 0.55, LX: 1.0, RX: 0.3, LZ: 0.35, RZ: 0.5, SQ: -0.06, TZ: 0.12, QU: 1.4}],
			[0.30, {CY: -0.55, LX: 0.3, RX: 1.0, LZ: 0.5, RZ: 0.35, SQ: 0.05, TZ: -0.12, QU: 1.4}]
		]
	},
	"danse_saute":
	{
		"b": 0,
		"s": [[0.05, 1.7]],
		"p":
		[
			[0.30, {LX: 2.5, RX: 2.5, LZ: 0.4, RZ: 0.4, SQ: 0.08, CZ: 0.12, QU: 2.0}],
			[0.30, {LX: 1.6, RX: 1.6, LZ: 0.8, RZ: 0.8, SQ: -0.08, CZ: -0.12, QU: 2.0}]
		]
	},
	"danse_valse":
	{
		"b": 0,
		"p":
		[
			[0.60, {LX: 1.35, RX: 1.1, LZ: 0.75, RZ: 0.15, CZ: 0.16, CY: 0.35, TZ: -0.14, SQ: 0.04}],
			[0.60, {LX: 1.1, RX: 1.35, LZ: 0.15, RZ: 0.75, CZ: -0.16, CY: -0.35, TZ: 0.14, SQ: 0.04}]
		]
	},
	"danse_bras":
	{
		"b": 0,
		"p":
		[
			[0.30, {RX: 2.6, RZ: 0.35, LX: 0.3, LZ: 0.6, CZ: 0.10, TZ: 0.10, SQ: 0.05}],
			[0.30, {RX: 1.2, RZ: 0.6, LX: 1.2, LZ: 0.6, SQ: -0.05}],
			[0.30, {LX: 2.6, LZ: 0.35, RX: 0.3, RZ: 0.6, CZ: -0.10, TZ: -0.10, SQ: 0.05}],
			[0.30, {RX: 1.2, RZ: 0.6, LX: 1.2, LZ: 0.6, SQ: -0.05}]
		]
	},
	"danse_carapace":
	{
		"b": 0,
		"p":
		[
			[0.60, {CY: 0.8, CZ: 0.14, LX: 0.8, RX: 0.8, LZ: 0.7, RZ: 0.7, TX: -0.10}],
			[0.60, {CY: -0.8, CZ: -0.14, LX: 0.8, RX: 0.8, LZ: 0.7, RZ: 0.7, TX: -0.10}]
		]
	},
	"chante":
	{
		# --- la fête
		"b": 0,
		"p":
		[
			[1.2, {LX: 0.8, RX: 1.2, LZ: 0.7, RZ: 0.5, TX: -0.24, CZ: 0.08, SQ: 0.05}],
			[1.2, {LX: 1.2, RX: 0.8, LZ: 0.5, RZ: 0.7, TX: -0.20, CZ: -0.08, SQ: 0.05}]
		]
	},
	"joue_orgue":
	{
		"b": 0,
		"p":
		[
			[0.34, {LX: 1.25, RX: 1.45, LZ: 0.25, RZ: -0.05, CX: 0.16, TX: 0.10, TZ: 0.12}],
			[0.34, {LX: 1.45, RX: 1.25, LZ: -0.05, RZ: 0.25, CX: 0.18, TX: 0.14, TZ: -0.10}],
			[0.34, {LX: 1.25, RX: 1.40, LZ: 0.05, RZ: 0.30, CX: 0.14, TX: -0.10, TZ: -0.12}],
			[0.34, {LX: 1.55, RX: 1.25, LZ: 0.30, RZ: 0.05, CX: 0.06, TX: -0.18, SQ: 0.04}]
		]
	},
	"porte_lampion": {"b": 0, "p": [[1.0, {LX: 1.35, RX: 1.35, LZ: -0.16, RZ: -0.16, TX: 0.12}]]},
	"lache_lampion":
	{
		"p":
		[
			[0.25, {LX: 1.1, RX: 1.1, LZ: -0.12, RZ: -0.12, SQ: -0.08, CX: 0.08}],
			[0.9, {LX: 2.75, RX: 2.75, LZ: 0.25, RZ: 0.25, SQ: 0.10, TX: -0.45, CX: -0.08}],
			[1.6, {LX: 2.3, RX: 2.3, LZ: 0.45, RZ: 0.45, TX: -0.50, CX: -0.05}]
		]
	},
	"admire":
	{
		"b": 0,
		"p":
		[[2.0, {TX: -0.42, CX: -0.06, LX: 0.4, RX: 0.4, TZ: 0.08}], [2.0, {TX: -0.38, CX: -0.05, LX: 0.4, RX: 0.4, TZ: -0.08}]]
	},
	"trinque":
	{
		"p":
		[
			[0.35, {RX: 1.5, SQ: 0.03}],
			[0.7, {RX: 2.3, RZ: 0.10, SQ: 0.07, TX: -0.16}],
			[0.5, {RX: 2.0, RZ: -0.30, TX: -0.22}],
			[0.4, {RX: 0.9}]
		]
	},
	"reverence":
	{
		"p":
		[
			[0.5, {RX: 1.1, RZ: 0.9, LZ: 0.6}],
			[0.9, {CX: 0.46, TX: 0.30, RX: 1.5, RZ: -0.30, LX: -0.5, LZ: 0.5, SQ: -0.05}],
			[0.5, {SQ: 0.03}]
		]
	},
	"echecs":
	{
		"b": 0,
		"p":
		[
			[2.2, {RX: 2.0, RZ: -0.30, TX: 0.26, CX: 0.16, TZ: 0.10}],
			[0.5, {RX: 1.35, RZ: 0.10, CX: 0.26, TX: 0.30}],
			[0.5, {RX: 1.2, RZ: -0.10, CX: 0.24, TX: 0.30}],
			[1.2, {CX: 0.02, TX: -0.05, SQ: 0.04, LZ: 0.3, RZ: 0.3}]
		]
	},
	"oui": {"p": [[0.16, {TX: 0.36}], [0.15, {TX: -0.06}], [0.16, {TX: 0.32}], [0.2, {TX: 0.0}]]},
	"non": {"p": [[0.16, {TY: 0.42}], [0.18, {TY: -0.42}], [0.18, {TY: 0.38}], [0.18, {TY: -0.25}], [0.2, {}]]},
	"sursaut":
	{
		"s": [[0.0, 2.3]],
		"p":
		[
			## Jeu d'acteur : une suite de poses que des ressorts rejoignent. Chaque geste part de la pose en cours, rien ne saute.
			[0.26, {LX: 1.6, RX: 1.6, LZ: 0.9, RZ: 0.9, TX: -0.25, CX: -0.18, SQ: 0.10, AV: -0.10}],
			[0.45, {LX: 0.8, RX: 0.8, LZ: 0.4, RZ: 0.4, TX: 0.05, CX: -0.06, AV: -0.08}]
		]
	},
	"penche":
	{
		"b": 0,
		"p":
		[
			## tête (oui, non, penchée), bras gauche et droit (levé devant, écarté), corps (penché, tourné, incliné), étirement, avancée, queue, cachette
			[1.2, {CX: 0.24, AV: 0.14, TZ: 0.12, LX: 1.9, LZ: -0.05, TX: -0.10}],
			[1.0, {CX: 0.20, AV: 0.12, TZ: -0.06, LX: 1.8, LZ: 0.0, TX: -0.06}]
		]
	},
	"rit":
	{
		"b": 0,
		"p":
		[
			[0.11, {TX: -0.34, LX: 0.75, RX: 0.75, LZ: -0.15, RZ: -0.15, SQ: 0.05, CX: -0.08}],
			[0.11, {TX: -0.20, LX: 0.65, RX: 0.65, LZ: -0.15, RZ: -0.15, SQ: -0.06, CX: 0.0}]
		]
	},
	"soupir": {"p": [[0.42, {SQ: 0.05, TX: -0.14, LZ: 0.12, RZ: 0.12}], [1.1, {SQ: -0.06, TX: 0.36, CX: 0.10, TZ: 0.05}]]},
	"reflechit":
	{
		## chaque geste : poses [durée, pose] ; "b" : reprend à cette pose tant que la réplique dure ; "s" : sauts [instant, élan]
		"b": 0,
		"p":
		[
			[1.1, {RX: 2.0, RZ: -0.30, TZ: 0.18, TY: 0.24, TX: -0.10}],
			[0.9, {RX: 2.05, RZ: -0.30, TZ: -0.08, TY: -0.18, TX: -0.08}]
		]
	},
	"joie":
	{
		"p":
		[
			[0.14, {SQ: -0.08, LX: 0.3, RX: 0.3}],
			[0.55, {LX: 2.6, RX: 2.6, LZ: 0.45, RZ: 0.45, TX: -0.20, SQ: 0.08, QU: 1.6}],
			[0.35, {LX: 1.4, RX: 1.4, LZ: 0.4, RZ: 0.4, QU: 1.2}]
		]
	},
	"joie_saute":
	{
		"s": [[0.12, 2.5], [0.62, 2.2], [1.08, 1.8]],
		"p":
		[
			[0.14, {SQ: -0.10, LX: 0.2, RX: 0.2}],
			[0.42, {LX: 2.5, RX: 2.5, LZ: 0.5, RZ: 0.5, TX: -0.16, QU: 2.0}],
			[0.42, {LX: 1.7, RX: 1.7, LZ: 0.7, RZ: 0.7, QU: 2.0}],
			[0.35, {LX: 2.2, RX: 2.2, LZ: 0.4, RZ: 0.4, QU: 1.5}]
		]
	},
	"triste":
	{
		"b": 0,
		"p":
		[[2.0, {TX: 0.36, CX: 0.10, SQ: -0.04, TZ: 0.06, QU: -0.5}], [2.0, {TX: 0.30, CX: 0.08, SQ: -0.03, TZ: -0.05, QU: -0.5}]]
	},
	"ecoute":
	{
		"b": 0,
		"p": [[1.4, {TZ: 0.32, TY: 0.18, RX: 2.35, RZ: 0.35, CZ: 0.06}], [1.4, {TZ: 0.38, TY: 0.24, RX: 2.4, RZ: 0.32, CZ: 0.08}]]
	},
	"ouvre":
	{
		"p":
		[
			[0.15, {LX: 0.5, RX: 0.5, LZ: -0.1, RZ: -0.1, SQ: -0.05}],
			[1.1, {LX: 0.85, RX: 0.85, LZ: 1.15, RZ: 1.15, TX: -0.14, SQ: 0.05, CX: -0.06}],
			[0.4, {LX: 0.5, RX: 0.5, LZ: 0.5, RZ: 0.5}]
		]
	},
	"dort":
	{
		"b": 1,
		"p":
		[
			[0.7, {TX: 0.25, SQ: -0.02}],
			[1.5, {TX: 0.58, TZ: 0.16, SQ: -0.05, CX: 0.10, CZ: 0.05}],
			[1.5, {TX: 0.44, TZ: 0.12, SQ: 0.02, CX: 0.05, CZ: 0.02}]
		]
	},
	"recule":
	{
		"b": 1,
		"p":
		[
			[0.3, {AV: -0.28, CX: -0.20, LX: 1.1, RX: 1.1, LZ: 0.2, RZ: 0.2}],
			[1.0, {AV: -0.24, CX: -0.10, LX: 0.8, RX: 0.8, LZ: 0.2, RZ: 0.2}]
		]
	},
	"tape":
	{
		"p":
		[
			[0.20, {RX: 2.3, CX: -0.10, SQ: 0.04}],
			[0.14, {RX: 0.7, CX: 0.16, SQ: -0.07}],
			[0.20, {RX: 2.0, CX: -0.05}],
			[0.20, {RX: 0.7, CX: 0.14, SQ: -0.06}]
		]
	},
	"cache":
	{
		"b": 0,
		"p":
		[
			[1.2, {LX: 2.2, RX: 2.2, LZ: -0.25, RZ: -0.25, TX: 0.30, CX: 0.10, SQ: -0.05, CA: 1.0}],
			[0.5, {LX: 2.2, RX: 2.2, LZ: -0.25, RZ: -0.25, TX: 0.20, CX: 0.06, CA: 0.78}]
		]
	},
	"croise":
	{
		"b": 0,
		"p":
		[
			[1.6, {LX: 1.15, RX: 1.15, LZ: -0.42, RZ: -0.42, TX: 0.06, TZ: 0.08, CX: -0.06, SQ: 0.02}],
			[1.6, {LX: 1.10, RX: 1.10, LZ: -0.42, RZ: -0.42, TX: 0.02, TZ: -0.08, CX: -0.05}]
		]
	},
	"regarde_ailleurs":
	{
		"p":
		[[0.9, {TY: 0.72, TZ: 0.10, TX: -0.06, CY: 0.20}], [0.35, {TY: 0.10, TZ: 0.05}], [0.7, {TY: 0.60, TX: -0.10, CY: 0.15}]]
	},
	"compte":
	{
		"b": 1,
		"p":
		[[0.2, {RX: 1.2}], [0.34, {RX: 1.85, RZ: 0.10, TX: -0.06, TZ: 0.08}], [0.34, {RX: 1.45, RZ: 0.10, TX: 0.12, TZ: 0.08}]]
	},
	"lit":
	{
		"b": 0,
		"p":
		[
			[0.9, {LX: 0.98, RX: 0.98, LZ: -0.40, RZ: -0.40, TX: 0.30, TY: 0.14, CX: 0.04}],
			[0.9, {LX: 1.02, RX: 1.02, LZ: -0.40, RZ: -0.40, TX: 0.34, TY: -0.14, CX: 0.05}]
		]
	},
	"curieux": {"p": [[1.3, {TZ: 0.32, AV: 0.08, CX: 0.10, TX: -0.05, QU: 0.6}], [0.8, {TZ: 0.18, AV: 0.05, CX: 0.05}]]},
	"chut": {"b": 0, "p": [[1.6, {RX: 2.15, RZ: -0.25, CX: 0.12, TX: 0.05, TZ: 0.05}]]},
	"creuse": {"p": [[0.2, {CX: 0.35, SQ: -0.12, AV: 0.05}], [0.3, {CX: 0.25, SQ: -0.08}]]},
	"vacille":
	{
		"b": 0,
		"p":
		[
			[0.26, {CZ: 0.20, TZ: -0.20, LZ: 1.1, RZ: 0.5, LX: 0.6, RX: 0.3, SQ: -0.06}],
			[0.26, {CZ: -0.20, TZ: 0.20, LZ: 0.5, RZ: 1.1, LX: 0.3, RX: 0.6, SQ: -0.02, CX: 0.08}]
		]
	},
	"brave":
	{
		"p":
		[
			[0.18, {SQ: -0.10, CX: 0.10, TX: 0.12}],
			[1.6, {LX: 0.35, RX: 0.35, LZ: 0.35, RZ: 0.35, CX: 0.16, TX: -0.08, SQ: 0.0, QU: 0.8}]
		]
	},
	"vent":
	{
		"b": 0,
		"p":
		[
			[0.3, {CX: 0.34, TX: 0.10, LX: 1.7, RX: 0.4, LZ: -0.1, RZ: 0.5, SQ: -0.05}],
			[0.3, {CX: 0.28, TX: 0.04, LX: 1.6, RX: 0.6, LZ: -0.1, RZ: 0.7, SQ: -0.03}]
		]
	}
}
var x := PackedFloat32Array()
var v := PackedFloat32Array()
var h := 0.0
var vh := 0.0
# tenu : main occupée ("L" ou "R") ; regard_y : où tourner la tête
var amp := 1.0
var bras := 1.0
var vif := 1.0
var tenu := ""
var regard_y := 0.0
var ouv := 0.0
var parle := false
var _file: Array = []
var _g := ""
var _i := 0
var _t := 0.0
var _tt := randf() * 20.0
var _sauts: Array = []
var _tg := 0.0
var _cote := 1.0
var garde := false
signal pose(n: String)


func _init() -> void:
	x.resize(N)
	v.resize(N)


func jouer(l: Array, tenir := false) -> void:
	_file = l.filter(func(g): return G.has(g))
	garde = tenir
	_suivant()


func ajouter(g: String) -> void:
	if G.has(g):
		_file.append(g)
		_suivant() if _g == "" else null


func _suivant() -> void:
	_g = _file.pop_front() if _file else ""
	_i = 0
	_t = 0.0
	_tg = 0.0
	_sauts = G[_g].get("s", []).duplicate() if _g != "" else []
	pose.emit(_g)


func cesser() -> void:
	garde = false
	_file = []
	_suivant() if _g != "" else null


func occupe() -> bool:
	return _g != ""


func geste() -> String:
	return _g


func sauter(e: float) -> void:
	if h <= 0.01:
		vh = e
		v[SQ] += 1.0


func accent(f := 1.0) -> void:
	## un mot appuyé : la tête marque le coup, une main part, le corps suit
	_cote = -_cote
	v[TX] += 1.7 * f * amp
	v[SQ] += 0.55 * f
	v[CX] += 0.35 * f
	if _g in ["", "ouvre", "compte", "montre"]:
		var c := LX if (_cote > 0.0) != (tenu == "L") and tenu != "L" else RX
		v[c] += 5.0 * f * amp
		v[c + 1] += 2.2 * f * amp


func reagir(hum: String) -> void:
	match hum:
		"joie":
			v[SQ] += 0.7
			v[TZ] += 0.9 * _cote
		"peur":
			v[CX] -= 1.0
			v[SQ] += 0.9
			v[TX] -= 0.8
		"effort":
			v[CX] -= 0.9
			v[TX] -= 0.6
		"triste", "murmure":
			v[TZ] += 1.1 * _cote
			v[CX] += 0.5
		_:
			v[TX] += 1.5
	_cote = -_cote


func avancer(d: float) -> void:
	d = minf(d, 0.05)
	_tt += d
	var but := PackedFloat32Array()
	but.resize(N)
	if _g != "":
		_t += d * vif
		_tg += d * vif
		var P: Array = G[_g].p
		var s: Dictionary = P[_i][1]
		var mir := tenu == "R"
		for c: int in s:
			var k := c
			var q: float = s[c]
			if mir:
				k = {LX: RX, LZ: RZ, RX: LX, RZ: LZ}.get(c, c)
				if c in [TY, TZ, CY, CZ]:
					q = -q
			if k in [LX, LZ, RX, RZ]:
				q *= bras * (0.22 if (tenu == "L" and k in [LX, LZ]) or (tenu == "R" and k in [RX, RZ]) else 1.0)
			else:
				q *= amp if q > 0.0 or k != SQ else 1.0
			but[k] += q
		while _sauts and _tg >= _sauts[0][0]:
			sauter(_sauts.pop_front()[1])
		if _t >= P[_i][0]:
			_t -= P[_i][0]
			_i += 1
			if _i >= P.size():
				var b: int = G[_g].get("b", -1)
				if b >= 0 and _file.is_empty() and garde:
					_i = b
				else:
					_suivant()
	# la vie au repos, puis la parole par-dessus
	but[TX] += 0.030 * sin(_tt * 1.3)
	but[TZ] += 0.035 * sin(_tt * 0.83)
	but[SQ] += 0.012 * sin(_tt * 1.9)
	but[LX] += 0.05 * sin(_tt * 1.5)
	but[RX] += 0.05 * sin(_tt * 1.5 + 1.0)
	but[LZ] += 0.04 + 0.03 * sin(_tt * 1.9)
	but[RZ] += 0.04 + 0.03 * sin(_tt * 1.9 + 0.5)
	but[CZ] += 0.012 * sin(_tt * 0.7)
	but[TY] += regard_y
	if parle:
		but[TX] += (0.32 - ouv) * 0.13 * amp
		but[SQ] += (ouv - 0.3) * 0.030
		but[TZ] += 0.06 * sin(_tt * 2.7) * amp
		but[LX] += (0.16 + 0.20 * sin(_tt * 3.1)) * amp * (0.2 if tenu == "L" else 1.0)
		but[RX] += (0.16 + 0.20 * sin(_tt * 3.7 + 1.3)) * amp * (0.2 if tenu == "R" else 1.0)
	var n := 2
	var e := d / n
	for q in n:
		for c in N:
			var w: float = FORCE[c] * vif
			v[c] += (w * w * (but[c] - x[c]) - 2.0 * FREIN[c] * w * v[c]) * e
			x[c] += v[c] * e
		if h > 0.0 or vh > 0.0:
			vh -= 15.0 * e
			h += vh * e
			if h <= 0.0:
				h = 0.0
				v[SQ] -= clampf(-vh * 0.55, 0.0, 1.6)
				vh = 0.0
