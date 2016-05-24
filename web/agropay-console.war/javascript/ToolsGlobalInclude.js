document.onselectstart = eventCheck;
document.oncontextmenu = eventCheck;
document.ondragstart = eventCheck;
document.onclick = eventCheck;
document.onmouseover = eventCheck;
document.onmousedown = eventCheck;
document.onmouseout = eventCheck;
var lastObj = null;

function eventCheck() {
    var tmpType = window.event.type;
    var evEl = window.event.srcElement;
    var srcTag = evEl.tagName.toLowerCase();
    var selectable = getVal(evEl, "textOp", "true");
    var dragable = getVal(evEl, "dragOp", "true");

    switch (tmpType) {
        case "selectstart":
        {
            if (srcTag != "input" && srcTag != "textarea" && !selectable) {
                window.event.returnValue = false;
            }
        }
            break;

        case "dragstart":
        {
            if (srcTag != "a" && srcTag != "input" && srcTag != "textarea" && !dragable) {
                window.event.returnValue = false;
            }
        }
            break;

        case "contextmenu":
        {
            if (selectable) {
                if (document.selection.type.toLowerCase() != "text") {
                    window.event.returnValue = false;
                }
            }
            else if (srcTag != "input" && srcTag != "textarea") {
                window.event.returnValue = false;
            }
        }
            break;

        case "click":
        {
            if (srcTag == "input") {
                if (lastObj != evEl) {
                    evEl.select();
                }
                lastObj = evEl;
            }
            window.status = "Done";
            return true;
        }
            break;

        case "mouseover":
        {
            window.status = "Done";
            return true;
        }
            break;
        case "mousedown":
        {
            window.status = "Done";
            return true;
        }
            break;
        case "mouseout":
        {
            window.status = "Done";
            return true;
        }
            break;
    }
    window.status = "Done";
    return true;
}

function getVal(el, type, value) {
    temp = el;
    while ((temp != null) && (temp.tagName != "HTML")) {
        if (eval("temp." + type) == value) {
            el = temp;
            return el;
        }
        temp = temp.parentElement;
    }
    return null;
}
