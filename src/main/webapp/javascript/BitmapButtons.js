function BB_getElement(el) {
    temp = el;
    while ((temp != null) && (temp.tagName != "TABLE")) {
        if (temp.tagName == "TR") {
            el = temp;
        }
        temp = temp.parentElement;
    }
    return el;
}

var lastel = null;

function switchon(el) {
    el = BB_getElement(el);
    lastel = el;
}

function switchoff(el) {
    if (lastel) {
        lastel.style.position = "relative";
        lastel.style.top = "0px";
        lastel.style.left = "0px";
    }
}

function switchpress(el) {
    if (lastel) {
        lastel.style.position = "relative";
        lastel.style.top = "1px";
        lastel.style.left = "1px";
    }
}