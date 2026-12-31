extends RefCounted

const SHEETS := {
	"yuri": {
		"name": "Yuri",
		"game_title": "Yuri's Crazy Endless Runner",
		"body": """[font_size=22][b]Yuri's Crazy Endless Runner[/b][/font_size]

[font_size=20][b]Genesis 3:24[/b][/font_size]
And He expelled the man; and at the east of the Garden of Eden He had cheruvim dwell along, with the whirling sword of flame, to guard the way to the Tree of Life.

• Classical Element: Earth
• Planetary Association: Uranus
• Cardinal Direction: North

[b]Game Description[/b]
Yuri's Crazy Endless Runner is a matching game of test of endurance, instinct and perseverance. Navigating a world of obstacles, collecting treasures and confronting creatures of the earth, Yuri must continually press forward.

[b]Biblical Attribution[/b]
Genesis 3:24 describes the cherubim guarding the entrance to Eden after humanity's expulsion. Yuri's biblical symbolism draws from this image of the guardian and the threshold between the profane and the sacred.

[b]The Mystical Correspondence[/b]
Yuri embodies the material and terrestrial aspect of the mystical universe.

Taurus, traditionally associated with Earth, provides the foundation for his symbolism. Earth corresponds to material substance, fertility, stability and the suit of Coins or Pentacles in the Tarot.

This symbolism is reflected in his gameplay:
• Coins: Represent material accumulation, earthly resources and the Pentacles.
• Golems: Represent matter animated into form, embodying the power of Earth.
• Bull imagery: Represents Taurus, strength, endurance and determination.
• Endless running: Represents the continual struggle through the material world.

Uranus introduces an additional dimension of disruption, awakening and transformation into Yuri's otherwise grounded symbolism.""",
	},
	"raph": {
		"name": "Raph",
		"game_title": "Raph's Funny Flight",
		"body": """[font_size=22][b]Raph's Funny Flight[/b][/font_size]

[font_size=20][b]Tobit 12:15[/b][/font_size]
I am Raphael, one of the seven angels who stand in the glorious presence of the Lord, ready to serve him.

• Classical Element: Air
• Planetary Association: Sun
• Cardinal Direction: East

[b]Game Description[/b]
Raph's Funny Flight is an aerial adventure centred around ascending through the heavens, navigating platforms and collecting chalices to sustain his journey.

[b]Biblical Attribution[/b]
Raphael is traditionally recognised in the Book of Tobit as a healing angel and divine guide. He accompanies Tobias on his journey, protects him and ultimately reveals his angelic identity.

His role encompasses healing, guidance, protection and divine providence.

[b]The Mystical Correspondence[/b]
Raph embodies the celestial and aerial aspect of the mystical universe.

Aquarius, represented by the Water Bearer, provides the foundation for his symbolism. Despite its association with water imagery, Aquarius is an Air sign, traditionally associated with intellect, communication and the transmission of knowledge.

This symbolism is reflected in his gameplay:
• Flight: Represents the element of Air and the ascent towards the heavens.
• Chalices: Represent Aquarius as the celestial cup bearer, as well as the suit of Cups in the Tarot.
• Health restoration: Reflects Raphael's traditional association with healing.
• Ascending platforms: Represent spiritual elevation and the journey towards higher understanding.

The Sun adds the symbolism of illumination, vitality and divine radiance.""",
	},
	"gabe": {
		"name": "Gabe",
		"game_title": "Gabe's Spectacular Collector",
		"body": """[font_size=22][b]Gabe's Spectacular Collector[/b][/font_size]

[font_size=20][b]Luke 1:19[/b][/font_size]
And speaking to him, the angel declared, “I am Gabriel, the one standing in God’s presence. I was commissioned to tell you and proclaim to you this good news.

• Classical Element: Water
• Planetary Association: Moon
• Cardinal Direction: West

[b]Game Description[/b]
Gabe's Spectacular Collector is an adventure of collection, transformation and supernatural combat. Through successive encounters with enemies, Gabe gathers resources and ultimately accesses the power of the Phoenix.

[b]Biblical Attribution[/b]
Gabriel is the heavenly messenger who announces the forthcoming birth of John the Baptist to Zechariah and the birth of Jesus Christ to the Virgin Mary. His biblical role is that of a divine intermediary, communicating heavenly revelation to humanity.

He represents proclamation, revelation and the transmission of divine knowledge.

[b]The Mystical Correspondence[/b]
Gabe embodies the transformative and regenerative aspect of the mystical universe.

Scorpio, a Water sign, provides the foundation for his symbolism. Its traditional esoteric imagery extends beyond the scorpion itself, incorporating the Eagle and the Phoenix as symbols of spiritual evolution.

This symbolism is reflected in his gameplay:
• Scorpions: Represent the lower or terrestrial expression of Scorpio.
• Eagle: Represents the elevated expression of Scorpio, associated with vision and transcendence.
• Phoenix: Represents regeneration, transformation and the emergence of a higher state.
• Collection: Represents the gathering of resources and the accumulation of power.

The Moon introduces symbolism associated with cycles, renewal, intuition and transformation.

The progression from Scorpion to Eagle to Phoenix gives Gabe one of the most interesting symbolic journeys among the four characters.""",
	},
	"mike": {
		"name": "Mike",
		"game_title": "Mike's Daunting Quest",
		"body": """[font_size=22][b]Mike's Daunting Quest[/b][/font_size]

[font_size=20][b]Revelation 12:7[/b][/font_size]
And war broke out in heaven, Michael and his angels making war against the dragon. The dragon and his angels fought,

• Classical Element: Fire
• Planetary Association: Mars
• Cardinal Direction: South

[b]Game Description[/b]
Mike's Daunting Quest is a journey through the Sephiroth of the Tree of Life. Armed with his combat abilities, Mike confronts draconic adversaries and other supernatural enemies as he progresses towards the highest reaches of the celestial structure.

[b]Biblical Attribution[/b]
Michael is the heavenly warrior and protector who leads the angelic host against the dragon in Revelation.

His role is one of divine warfare, protection and the triumph of heavenly order over rebellious forces.

[b]The Mystical Correspondence[/b]
Mike embodies the martial and purifying aspect of the mystical universe.

Fire represents destruction, purification, illumination and transformation. Mars, traditionally associated with warfare, courage and conflict, reinforces his identity as a celestial warrior.

This symbolism is reflected in his gameplay:
• Draconic enemies: Represent the forces of chaos and opposition to heavenly order.
• Combat: Represents Michael's martial role in the heavenly conflict.
• The Tree of Life: Provides the mystical framework through which Mike's journey progresses.
• Ascending towards Keter: Represents the pursuit of the highest Sephirah and the culmination of his journey.

Mike's campaign therefore becomes an allegorical journey through the Tree of Life, culminating in the symbolic ascent towards the Crown.""",
	},
}


static func sheet_for(game_id: String) -> Dictionary:
	return (SHEETS.get(game_id, {}) as Dictionary).duplicate(true)
