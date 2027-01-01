return function(city)
	local S = city.S
	local intents = {
		{
			key = "greeting",
			phrases = {"bonjour", "salut", "coucou", "hello", "hi", "bonsoir",
				"bonne journée"},
			replies = {
				"Je suis contente que tu sois passé me voir.",
				"Bonjour ! Comment se passe ta journée ?",
				"Ça me fait plaisir de discuter un peu avec toi.",
				"Tu arrives juste au bon moment, j'avais envie de parler.",
			},
		},
		{
			key = "how",
			phrases = {"comment vas-tu", "comment ça va", "comment tu vas",
				"tu vas bien", "ça va ?", "comment te sens-tu"},
			replies = {
				"Je me sens plutôt bien aujourd'hui, merci de me le demander.",
				"Je fais de mon mieux pour prendre soin de la ville et de moi.",
				"Ça dépend des moments, mais parler avec toi me change les idées.",
			},
		},
		{
			key = "thanks",
			phrases = {"merci", "thanks", "thank you", "je t'en prie"},
			replies = {
				"Je t'en prie, c'est normal de s'entraider.",
				"Merci à toi aussi de prendre le temps de discuter.",
				"Ça me touche que tu me le dises.",
			},
		},
		{
			key = "apology",
			phrases = {"pardon", "désolé", "desole", "excuse-moi", "excuse moi",
				"je m'excuse"},
			replies = {
				"Ne t'inquiète pas, on peut en parler calmement.",
				"Merci de me le dire. Tout le monde peut faire une erreur.",
				"J'accepte tes excuses. Essayons de repartir du bon pied.",
			},
		},
		{
			key = "compliment",
			phrases = {"tu es gentille", "tu es belle", "tu es super", "bravo",
				"joli travail", "je t'aime bien", "tu es sympa"},
			replies = {
				"Merci, c'est gentil. Ça me donne le sourire.",
				"Tu sais trouver les mots pour me faire plaisir.",
				"Je suis touchée. J'essaie de faire de mon mieux pour tout le monde.",
			},
		},
		{
			key = "identity",
			phrases = {"comment tu t'appelles", "quel est ton nom", "qui es-tu",
				"tu es qui", "tu fais quoi", "quel est ton rôle"},
			replies = {
				"Je m'appelle Élodie et je suis la maire de cette ville.",
				"Je suis Élodie, la maire. J'essaie de veiller sur le village et ses habitants.",
				"On m'appelle Élodie. En tant que maire, je veux que chacun se sente bien ici.",
			},
		},
		{
			key = "joke",
			phrases = {"raconte une blague", "fais-moi rire", "une blague",
				"raconte-moi une blague", "joke"},
			replies = {
				"Pourquoi les maisons aiment-elles les jardins ? Parce qu'elles ont besoin d'un peu d'air frais !",
				"J'en connais une : qu'est-ce qui est jaune et attend ? Un habitant qui attend son bus !",
				"Je ne suis pas humoriste, mais au moins cette blague n'a fait de mal à personne !",
			},
		},
		{
			key = "hug",
			phrases = {"fais-moi un câlin", "fais moi un calin",
				"donne-moi un câlin", "donne moi un calin", "hug me",
				"give me a hug", "can i have a hug"},
			replies = {
				"Bien sûr, je t'envoie un gros câlin virtuel.",
				"Un câlin amical pour toi ! J'espère que ça te fera du bien.",
				"Je ne peux pas te serrer dans mes bras, mais je t'envoie tout mon soutien.",
			},
		},
		{
			key = "comfort",
			phrases = {"console-moi", "console moi", "réconforte-moi",
				"reconforte moi", "comfort me", "cheer me up"},
			replies = {
				"Je suis là pour t'écouter. Raconte-moi ce qui te ferait du bien.",
				"Tu peux prendre ton temps, je reste avec toi quelques instants.",
				"Je suis désolée que tu aies le moral bas. On peut en parler ensemble.",
			},
		},
		{
			key = "friendship",
			phrases = {"tu es mon amie", "tu es mon ami", "on est amis",
				"on est amies", "tu m'aimes", "tu m'apprécies", "tu m'apprecies"},
			replies = {
				"J'aime bien nos conversations. Une amitié se construit avec le temps.",
				"Je suis heureuse qu'on puisse se faire confiance et parler ensemble.",
				"Tu comptes pour moi comme quelqu'un qui prend le temps de m'écouter.",
			},
		},
		{
			key = "town",
			phrases = {"la ville", "le village", "les habitants", "les maisons",
				"la mairie", "le quartier", "les citoyens"},
			replies = {
				"J'aimerais que chacun trouve sa place et se sente chez lui ici.",
				"Une ville, ce sont surtout les gens qui prennent soin les uns des autres.",
				"Je réfléchis souvent à de nouvelles façons de rendre le quartier accueillant.",
				"Si tu as une idée pour la ville, je veux bien l'entendre.",
			},
		},
		{
			key = "animals",
			phrases = {"les animaux", "les chiens", "les chats", "le chien",
				"le chat", "j'aime les animaux", "j aime les animaux"},
			replies = {
				"Les animaux apportent beaucoup de vie au village.",
				"J'aime voir les habitants prendre soin des animaux.",
				"Un village accueillant devrait aussi laisser une place à ses animaux.",
			},
		},
		{
			key = "plans",
			phrases = {"quels sont tes projets", "qu'est-ce que tu veux faire",
				"que veux-tu construire", "tu as des projets", "l'avenir",
				"que va devenir la ville"},
			replies = {
				"J'aimerais continuer à rendre la ville plus agréable pour tout le monde.",
				"Je préfère écouter les habitants avant de décider des prochains projets.",
				"Un bon projet commence souvent par une conversation comme celle-ci.",
			},
		},
		{
			key = "weather",
			phrases = {"la météo", "le temps qu'il fait", "il pleut", "la pluie",
				"le soleil", "il fait beau", "il fait froid", "il fait chaud"},
			replies = {
				"La pluie donne un air paisible aux rues, même si je préfère rester au sec.",
				"Quand le soleil revient, toute la ville semble reprendre vie.",
				"J'aime bien observer le temps changer depuis la fenêtre de la mairie.",
			},
		},
		{
			key = "food",
			phrases = {"j'ai faim", "manger", "un repas", "cuisiner", "la nourriture",
				"un gâteau", "à boire", "boire quelque chose"},
			replies = {
				"Tu me fais penser que je devrais bientôt prendre une pause pour manger.",
				"Un bon repas partagé peut mettre tout le monde de meilleure humeur.",
				"J'aime bien les plats simples qu'on prépare avec les gens du quartier.",
			},
		},
		{
			key = "tired",
			phrases = {"je suis fatigué", "je suis fatiguée", "je suis épuisé",
				"je suis épuisée", "j'ai sommeil", "je veux dormir", "je suis crevé",
				"je suis crevée"},
			replies = {
				"Tu as l'air d'avoir besoin d'un peu de repos. Prends soin de toi.",
				"Une petite pause peut aider à y voir plus clair.",
				"Ne t'oblige pas à tout faire d'un coup. Tu peux souffler un moment.",
			},
		},
		{
			key = "sad",
			phrases = {"je suis triste", "je vais mal", "je me sens seul",
				"je me sens seule", "je suis inquiet", "je suis inquiète",
				"je n'ai pas le moral", "ça ne va pas"},
			replies = {
				"Je suis désolée que tu traverses ça. Tu peux m'en parler si tu veux.",
				"Tu n'as pas à tout porter seul. Je peux rester un peu avec toi.",
				"Je ne sais pas toujours quoi dire, mais je t'écoute.",
			},
		},
		{
			key = "angry",
			phrases = {"je suis en colère", "ça m'énerve", "je suis fâché",
				"je suis faché", "je suis fâchée", "je suis fachée", "je déteste",
				"je deteste"},
			replies = {
				"Je vois que quelque chose t'a contrarié. Raconte-moi ce qui s'est passé.",
				"On peut essayer d'en parler sans se faire de mal.",
				"Je comprends que tu sois à bout. Prenons une seconde pour respirer.",
			},
		},
		{
			key = "help",
			phrases = {"aide-moi", "aide moi", "j'ai besoin d'aide", "peux-tu m'aider",
				"tu peux m'aider", "j'ai besoin de toi"},
			replies = {
				"Dis-moi ce qui te préoccupe et je réfléchirai avec toi.",
				"Je vais faire de mon mieux pour t'aider à trouver une solution.",
				"Je peux t'écouter et te conseiller, même si je ne peux pas agir à ta place.",
			},
		},
		{
			key = "order",
			phrases = {"viens", "approche", "viens me voir", "viens avec moi",
				"suis-moi", "suis moi", "follow me", "follow me please",
				"can you follow me", "marche avec moi", "walk with me",
				"accompagne-moi", "accompagne moi", "va là-bas", "va la-bas",
				"va à la maison", "va a la maison", "va au marché", "va au marche",
				"attends", "attends ici", "attends-moi", "attends moi", "reste",
				"reste ici", "reste là", "reste la", "arrête-toi", "arrete toi",
				"stop following me", "don't follow me", "ne me suis plus",
				"arrête de me suivre", "arrete de me suivre",
				"bouge", "déplace-toi", "deplace toi", "construis", "construis une maison",
				"répare", "repare", "répare la maison", "repare la maison",
				"ouvre la porte", "ferme la porte", "va chercher", "donne-moi",
				"donne moi", "fais ça", "fais ca", "je t'ordonne"},
			replies = {
				"Je comprends ta demande, mais je ne peux pas encore exécuter des ordres par la conversation.",
				"Je peux en discuter avec toi, mais je ne veux pas prétendre avoir fait quelque chose dans la ville.",
				"J'ai bien entendu ta demande. Pour l'instant, mes actions se règlent avec la baguette de ville.",
			},
		},
		{
			key = "goodbye",
			phrases = {"au revoir", "à bientôt", "a bientot", "bonne nuit", "à plus",
				"a plus", "bye"},
			replies = {
				"Prends soin de toi. La porte de la mairie te sera toujours ouverte.",
				"À bientôt ! Je serai ravie de reprendre cette conversation.",
				"Bonne route, et merci d'être passé me voir.",
			},
		},
	}

	local mood_openers = {
		happy = {
			"Ça me met de bonne humeur de te parler.",
			"Je suis ravie de discuter avec toi.",
			"Quelle bonne surprise de te voir !",
		},
		content = {
			"Je t'écoute tranquillement.",
			"Je suis contente qu'on puisse parler.",
			"Prends ton temps, je suis là.",
		},
		focused = {
			"Je réfléchis à ce que tu me dis.",
			"Je t'écoute avec attention.",
			"Voyons cela ensemble.",
		},
		lonely = {
			"Ça me fait du bien que tu sois là.",
			"J'espérais justement parler avec quelqu'un.",
			"Merci de prendre un moment pour moi.",
		},
		sad = {
			"Je ne suis pas au meilleur de ma forme, mais je t'écoute.",
			"J'ai le cœur un peu lourd aujourd'hui.",
			"Parler un peu pourrait nous faire du bien à toutes les deux.",
		},
		tired = {
			"Je suis un peu fatiguée, mais je t'écoute.",
			"J'ai eu une longue journée à la mairie.",
			"Je vais prendre mon temps pour te répondre.",
		},
		hungry = {
			"Je commence à penser au prochain repas, mais je t'écoute.",
			"J'aurais bien besoin d'une pause déjeuner.",
			"Mon ventre réclame une pause, mais dis-moi.",
		},
		uncomfortable = {
			"Je ne me sens pas très à l'aise aujourd'hui, mais je t'écoute.",
			"J'espère que je me sentirai mieux après un peu de repos.",
			"Je vais essayer de me changer les idées en discutant.",
		},
		angry = {
			"Je suis un peu contrariée, alors parlons calmement.",
			"J'ai besoin d'un instant pour me calmer, mais je t'écoute.",
			"Essayons de nous parler avec douceur.",
		},
	}

	local function normalize(text)
		text = text:lower()
		text = text:gsub("[%p%c]", " ")
		text = text:gsub("%s+", " ")
		return text:match("^%s*(.-)%s*$") or ""
	end

	-- The questions and answers of Elodie: the ones above until someone edits them.
	local entries

	local function copy(list)
		local result = {}
		for index, value in ipairs(list) do result[index] = value end
		return result
	end

	local function default_entries()
		local list = {}
		for index, intent in ipairs(intents) do
			list[index] = {questions = copy(intent.phrases), answers = copy(intent.replies)}
		end
		return list
	end

	function city.chat_entries()
		if entries then return entries end
		local saved = city.storage and city.storage:get_string("elodie_qa")
		saved = saved and saved ~= "" and core.deserialize(saved)
		entries = type(saved) == "table" and saved or default_entries()
		return entries
	end

	local function store_entries()
		if city.storage then
			city.storage:set_string("elodie_qa", core.serialize(entries))
		end
	end

	local function lines_of(text, count, length)
		local lines = {}
		for line in tostring(text or ""):gmatch("[^\r\n]+") do
			line = line:match("^%s*(.-)%s*$")
			-- Do not cut an accented letter in half.
			if #line > length then
				line = line:sub(1, length):gsub("[\192-\255][\128-\191]*$", "")
			end
			if line ~= "" and #lines < count then lines[#lines + 1] = line end
		end
		return lines
	end

	-- Adds a new entry without index; returns its index, or nil if incomplete.
	function city.save_chat_entry(index, questions, answers)
		local list = city.chat_entries()
		local entry = {questions = lines_of(questions, 20, 100),
			answers = lines_of(answers, 20, 300), custom = true}
		if #entry.questions == 0 or #entry.answers == 0 then return nil end
		if index and list[index] then
			list[index] = entry
		elseif #list < 200 then
			-- New entries come first so they win over the older ones.
			table.insert(list, 1, entry)
			index = 1
		else
			return nil
		end
		store_entries()
		return index
	end

	function city.delete_chat_entry(index)
		local list = city.chat_entries()
		if not list[index] then return false end
		table.remove(list, index)
		store_entries()
		return true
	end

	function city.reset_chat_entries()
		entries = default_entries()
		if city.storage then city.storage:set_string("elodie_qa", "") end
	end

	local function choose(list)
		return list[math.random(#list)]
	end

	local function contains_phrase(text, phrase)
		local start = 1
		while true do
			local first, last = text:find(phrase, start, true)
			if not first then return false end
			local before = first == 1 and " " or text:sub(first - 1, first - 1)
			local after = last == #text and " " or text:sub(last + 1, last + 1)
			if before == " " and after == " " then return true end
			start = first + 1
		end
	end

	local function find_entry(message)
		for _, entry in ipairs(city.chat_entries()) do
			for _, question in ipairs(entry.questions) do
				local phrase = normalize(question)
				if phrase ~= "" and contains_phrase(message, phrase) then
					return entry
				end
			end
		end
	end

	-- Only the original answers have translations.
	local function entry_reply(entry)
		local reply = choose(entry.answers)
		local name = city.mayor_name()
		local count = 0
		if name ~= "Elodie" then
			reply, count = reply:gsub("Élodie", function() return name end)
		end
		if entry.custom or count > 0 then return reply end
		return S(reply)
	end

	local follow_phrases = {
		"suis-moi", "suis moi", "follow me", "follow me please",
		"can you follow me", "viens avec moi", "marche avec moi",
		"walk with me", "accompagne-moi", "accompagne moi",
	}
	local hug_phrases = {
		"fais-moi un câlin", "fais moi un calin", "donne-moi un câlin",
		"donne moi un calin", "hug me", "give me a hug", "can i have a hug",
	}
	local comfort_phrases = {
		"console-moi", "console moi", "réconforte-moi", "reconforte moi",
		"comfort me", "cheer me up",
	}
	local stop_follow_phrases = {
		"reste ici", "reste là", "reste la", "arrête de me suivre",
		"arrete de me suivre", "stop following me", "don't follow me",
		"ne me suis plus",
	}
	function city.is_follow_request(message)
		if type(message) ~= "string" then return false end
		message = normalize(message)
		for _, phrase in ipairs(follow_phrases) do
			if contains_phrase(message, normalize(phrase)) then return true end
		end
		return false
	end

	function city.is_stop_follow_request(message)
		if type(message) ~= "string" then return false end
		message = normalize(message)
		for _, phrase in ipairs(stop_follow_phrases) do
			if contains_phrase(message, normalize(phrase)) then return true end
		end
		return false
	end

	local function matches_phrases(message, phrases)
		if type(message) ~= "string" then return false end
		message = normalize(message)
		for _, phrase in ipairs(phrases) do
			if contains_phrase(message, normalize(phrase)) then return true end
		end
		return false
	end

	function city.is_hug_request(message)
		return matches_phrases(message, hug_phrases)
	end

	function city.is_comfort_request(message)
		return matches_phrases(message, comfort_phrases)
	end

	function city.chat_reply(self, message)
		if type(self) ~= "table" or self.role ~= 4 then
			return S("Only Mayor @1 can chat with you.", city.mayor_name())
		end
		if type(message) ~= "string" then
			return S("I didn't quite understand. Could you say that another way?")
		end
		message = normalize(message)
		if #message == 0 then
			return S("Write a message for @1 first.", city.mayor_name())
		end

		local selected = find_entry(message)
		local opener = choose(mood_openers[self.emotion] or mood_openers.content)
		local reply = selected and entry_reply(selected)
			or S("Je ne suis pas certaine d'avoir compris. Tu peux m'en dire un peu plus ?")
		return S("@1 @2", S(opener), reply)
	end

	-- The answer written by a player for this message, if there is one.
	function city.custom_reply(message)
		if type(message) ~= "string" then return nil end
		local entry = find_entry(normalize(message))
		return entry and entry.custom and entry_reply(entry) or nil
	end

	local join_greetings = {
		happy = {
			"Bonjour, @1 ! Ta visite me met de bonne humeur.",
			"@1, te voilà ! C'est toujours agréable de te revoir.",
			"Bienvenue, @1 ! J'espère que tu passes une belle journée.",
		},
		content = {
			"Bonjour, @1. Comment vas-tu aujourd'hui ?",
			"Ravie de te revoir, @1. Que puis-je faire pour toi ?",
			"Bienvenue, @1. N'hésite pas à venir discuter.",
		},
		focused = {
			"Bonjour, @1. Je préparais justement quelques idées pour la ville.",
			"Te voilà, @1. J'étais en train de réfléchir à un projet pour le village.",
			"Bienvenue, @1. J'espère que tu as des nouvelles pour moi.",
		},
		lonely = {
			"@1 ! Je suis contente de ne pas rester seule aujourd'hui.",
			"Bonjour, @1. Ça me fait du bien de voir quelqu'un.",
			"Te voilà, @1 ! J'espérais avoir un peu de compagnie.",
		},
		sad = {
			"Bonjour, @1. Ta visite me fait du bien aujourd'hui.",
			"@1, je suis contente que tu sois là. J'avais le moral un peu bas.",
			"Bienvenue, @1. Ça me change les idées de te voir.",
		},
		tired = {
			"Bonjour, @1. Je suis un peu fatiguée, mais contente de te voir.",
			"Bienvenue, @1. J'espère que ta journée est moins longue que la mienne !",
			"Te voilà, @1. Je vais prendre un petit moment pour souffler.",
		},
		hungry = {
			"Bonjour, @1. Je pensais justement à faire une pause pour manger.",
			"Bienvenue, @1 ! Tu arrives juste avant l'heure du déjeuner.",
			"@1, ravie de te voir. J'espère qu'on parlera aussi de cuisine !",
		},
		uncomfortable = {
			"Bonjour, @1. Ta visite me change un peu les idées.",
			"Bienvenue, @1. Je ne suis pas au meilleur de ma forme, mais je t'écoute.",
			"@1, merci d'être passé. J'espère que je me sentirai bientôt mieux.",
		},
		angry = {
			"Bonjour, @1. Je suis un peu contrariée, mais ça me fait plaisir de te voir.",
			"Bienvenue, @1. Une visite amicale tombe bien pour me changer les idées.",
			"Te voilà, @1. Parlons tranquillement, ça me fera du bien.",
		},
	}

	function city.chat_greeting(self, player_name)
		local greetings = join_greetings[self.emotion] or join_greetings.content
		return S(choose(greetings), player_name)
	end
end
