* Preface
	The contents of this Readme were translated from Japanese into English using machine translation, so it's the sentences very difficult to read, but please pardon.

* The explanation about this script
	This package contains the tools needed to create really fun and customizable speech bubbles.
	Customizations include:
		-Speech speed
		-Sound effects when the text is read
		-Font color and size
		-Each text bubble can be different
		-The icon of the speaker can be changed per read"

* The use way explanation of a script

Popopo_text.cs:
	* Preparations
		Please make Text to indicate sentences using uGUI.
		Please add Popopo_text to GameObject. AudioSource is added automatically at the same time, but setting isn't necessary in particular.
	
	* TargetText
		Please designate Text which shows sentences to TargetText.
		When Popopo_text is added to Text, and TargetText isn't designated at the time of script execution, the Text is designated automatically.

	* TargetImage
		Please designate Image which shows a facial picture to TargetImage. When it isn't necessary to indicate a facial picture, it isn't necessary to designate it.

	* DefaultFont
		When DefaultFont isn't designated, a font of Text designated in TargetText is used as a basic font.

	* AutoStart
		When AutoStart is True, indication of sentences starts automatically.
		MessageStart() which is Popopo_text when I'd like to begin indication of sentences by optional timing, Please call.

	* MouseFeed
		MouseFeed can skip sentences by a mouse click in case of True.

	* SkipKey
		A skip of sentences becomes possible by the key designated in SkipKey.

	* DefaultSplite
		When a facial picture isn't designated, the picture designated in DefaultSplite will be an indicated picture.

	* NotPronunciation
		NotPronunciation can designate the character which doesn't want to make a sound.

	* EndStopThis
		When the price of EndStopThis is True, when having finished being indicated, sentences stop Popopo_text.

	* Dictionary
		Dictionary is the list from which a specific character string is changed to a different character string.
		Yout designate the number of the changed word and make the input form fluctuate, and BeforeConversion and AfterConversion are designated.

	* Messages
		Messages is indicated sentences and a setting list of the method of representing.
		You designate the number of the indicated sentences and make the input form fluctuate, and designate setting variously.

		* Text
			Text establishes indicated sentences.
			When using a rich text,< color>,< size>,< b> and< i> can be used.
			A< time> tag can be used as an original tag.
			When You describe <time=0.5>hoge</time>, the drawing speed of sentences is changed at 0.5 seconds temporarily.

		* TextSpeed
			The indication space of 1 character is designated by the number of seconds.
			When designating it at 0 seconds, sentences are indicated in a moment.

		* FeedSpeed
			The number of seconds until it begins to indicate the next sentences is designated.

		* LongVoice
			When the long sound file which is already made is designated, the sound rings at the time of starting of sentences.

		* ShortVoice
			When indicating the character, the sound file which rings is designated.
			When more than one sound file is designated, a sound file rings at random.

		* Face
			When indicating sentences, the facial picture indicated at the same time is designated.

		* DefaultFeed
			It's established whether the next sentences are indicated automatically.

		* ChangeFont
			A font of indicated sentences is designated.

		* FontSize
			A font size of indicated sentences is designated.

		* TextColor
			The color of the indicated sentences is designated.

MultiLanguage.cs:
	This script is added to the same object as the object to which Popopo_text.cs was added and it's used.
	* System Language
		The language which is changed by a language of the system that software works is established.
	* Besides That
		When applying setting of this script by all system languages besides the designated language, this item is set as True.
	* Change Text
		A text after a change is established. The setting method is same as Messages in Popopo_text.cs.

* Version
	[2016/08/17]Ver0.8
			Release
	[2016/08/18]Ver0.8.1
			Added Readme_ja.
			Debug AutoStart.
	[2016/08/27]Ver0.8.2
			Added MultiLanguage.cs
