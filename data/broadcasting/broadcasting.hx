import flixel.effects.FlxFlicker;
import flixel.text.FlxText;

var cutsceneEndPos:Float = 10.405;

var objects:Array<Dynamic> = [];

var bla:FlxSprite;
var bg:FlxSprite;
var logo:FlxSprite;
var col:FlxSprite;
var txt:FlxText;
var xtrTxt:FlxText;

function onCreate() {
	bg = new FlxSprite().loadGraphic(Paths.image(getVar('stageDir') + '/cutscene/bg'));
	bg.antialiasing = ClientPrefs.data.antialiasing;
	bg.scale.x = bg.scale.y = (FlxG.height / bg.height);
	bg.screenCenter();

	logo = new FlxSprite().loadGraphic(Paths.image(getVar('stageDir') + '/cutscene/logo'));
	logo.antialiasing = ClientPrefs.data.antialiasing;
	logo.screenCenter();

	col = new FlxSprite().makeGraphic(1, 1);
	col.scale.set(FlxG.width, FlxG.height);
	col.updateHitbox();
	col.screenCenter();
	col.color = FlxColor.BLACK;

	bla = col.clone();
	bla.scale.set(FlxG.width, FlxG.height);
	bla.updateHitbox();
	bla.screenCenter();
	bla.color = FlxColor.BLACK;

	txt = new FlxText(0, 0, FlxG.width, 'BEWARE OF THE MOON').setFormat(
		Paths.font('vcr.ttf'),
		80,
		FlxColor.WHITE,
		'center'
	);
	txt.antialiasing = ClientPrefs.data.antialiasing;
	txt.y = ((FlxG.height - txt.height) / 2) - 40;
	txt.visible = false;

	xtrTxt = new FlxText(0, 0, FlxG.width, 'it\'s watching you.').setFormat(
		Paths.font('vcr.ttf'),
		40,
		FlxColor.WHITE,
		'center'
	);
	xtrTxt.antialiasing = ClientPrefs.data.antialiasing;
	xtrTxt.y = ((FlxG.height - xtrTxt.height) / 2) + 40;
	xtrTxt.visible = false;

	return;
}

function onCreatePost() {
	objects.push(col);
	objects.push(bla);
	objects.push(bg);
	objects.push(txt);
	objects.push(xtrTxt);
	objects.push(logo);

	getVar('cutsceneGroup').add(bla);
	getVar('cutsceneGroup').add(bg);
	getVar('cutsceneGroup').add(txt);
	getVar('cutsceneGroup').add(xtrTxt);
	getVar('cutsceneGroup').add(logo);
	getVar('cutsceneGroup').add(col);

	game.camHUD.alpha = 0;

	return;
}

function onSongStart() {
	game.inCutscene = true;
	game.camGame.alpha = 0;

	onPrepareCutscene();

	return;
}

function onPrepareCutscene() {
	FlxTween.tween(
		col,
		{alpha: 0},
		4 / game.playbackRate,
		{
			ease: FlxEase.linear,
			startDelay: 1 / game.playbackRate
		}
	);

	new FlxTimer().start(4.5 / game.playbackRate, function(_) {
		FlxTween.tween(
			col,
			{alpha: 1},
			1 / game.playbackRate,
			{ease: FlxEase.quartIn}
		);

		FlxTween.tween(
			logo,
			{y: logo.y + 500},
			1 / game.playbackRate,
			{ease: FlxEase.quartIn}
		);
	});

	new FlxTimer().start(5.55 / game.playbackRate, function(_) {
		bg.visible = false;
		txt.visible = true;
		col.visible = false;

		FlxFlicker.flicker(
			txt,
			0.2 / game.playbackRate,
			0.02 / game.playbackRate
		);
	});

	new FlxTimer().start(8.14 / game.playbackRate, function(_) {
		xtrTxt.visible = true;

		FlxFlicker.flicker(
			xtrTxt,
			0.2 / game.playbackRate,
			0.02 / game.playbackRate
		);
	});

	new FlxTimer().start(10.3 / game.playbackRate, function(_) {
		bg.visible = true;
		bg.alpha = 0.25;

		FlxFlicker.flicker(
			bg,
			0.1 / game.playbackRate,
			0.04 / game.playbackRate,
			true,
			true,
			function() {
				bg.visible = false;
			}
		);
	});

	new FlxTimer().start(cutsceneEndPos / game.playbackRate, function(_) {
		onFinishTransition();
	});
}

function onFinishTransition() {
	if (ClientPrefs.data.flashing)
		col.color = FlxColor.WHITE;

	col.visible = true;

	bg.loadGraphic(Paths.image(getVar('stageDir') + '/cutscene/bgEnd'));
	bg.visible = true;
	bg.alpha = 0.35;

	txt.text = Paths.getTextFromFile(
		'data/' +
		Paths.formatToSongPath(PlayState.SONG.song) +
		'/0.txt'
	);

	txt.visible = true;
	xtrTxt.visible = true;

	FlxFlicker.flicker(
		col,
		0.18 / game.playbackRate,
		0.05 / game.playbackRate,
		true,
		true,
		function() {
			game.camGame.alpha = 1.0;
			game.camHUD.alpha = 1.0;

			for (obj in objects) {
				obj.kill();
				obj.destroy();
			}

			game.inCutscene = false;
		}
	);
}