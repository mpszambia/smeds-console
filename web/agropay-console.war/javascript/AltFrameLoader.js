function startwin(url, width, height) {
    LeftPosition = (screen.width) ? (screen.width - width) / 2 : 0;
    TopPosition = (screen.height) ? (screen.height - height) / 2 : 0;
    win = window.open(url, "", "height=" + height + ", width=" + width + ", left=" + LeftPosition + ", top=" + TopPosition + ", toolbar=0, location=0,directories=0,status=0,menuBar=0,scrollBars=0,resizable=0");
    win.focus();
}

function AFL_GetSide(parframe) {
    // this is now recursive rather than the old nested approach - al
    var frame;
    var out;
    if (parframe) frame = parframe.parent; else frame = frames.parent;
    if (frame.name == "convea_leftframe" || frame.name == "convea_rightframe") return (frame); else out = AFL_GetSide(frame);
    return out;
}

function loaddoc(loc, nested) {
    if (top.opener) return;

    var currentFrame = AFL_GetSide(); //nest.name.toLowerCase();

    if (currentFrame.name == "convea_leftframe") {
        if (currentFrame.parent.frames["convea_rightframe"]) {
            top.frames["ConveaFrame"].frames["topFrame"].launchApp(1, loc, 0, 0, 0, 0, 0);
        }
        else {
            top.frames["ConveaFrame"].frames["topFrame"].launchApp(0, loc, 0, 0, 0, 0, 0);
        }
    }
    else if (currentFrame.name == "convea_rightframe") {
        top.frames["ConveaFrame"].frames["topFrame"].launchApp(0, loc, 0, 0, 0, 0, 0);
    }
    else frames.parent.document.location.replace(loc);
}