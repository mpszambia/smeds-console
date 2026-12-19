function createButton(el) {

    el.attachEvent("onmouseover", createButton.overToolBarButtons);
    el.attachEvent("onmouseout", createButton.outToolBarButtons);
    el.attachEvent("onmousedown", createButton.downToolBarButtons);
    el.attachEvent("onmouseup", createButton.upToolBarButtons);
    el.attachEvent("onclick", createButton.clickToolBarButtons);
    el.attachEvent("ondblclick", createButton.clickToolBarButtons);
    el.attachEvent("onkeypress", createButton.keypressToolBarButtons);
    el.attachEvent("onkeyup", createButton.keyupToolBarButtons);
    el.attachEvent("onkeydown", createButton.keydownToolBarButtons);
    el.attachEvent("onfocus", createButton.focusToolBarButtons);
    el.attachEvent("onblur", createButton.blurToolBarButtons);

    el.className = "ToolBarButtons";

    el.setEnabled = createButton.setEnabled;
    el.getEnabled = createButton.getEnabled;
    el.setValue = createButton.setValue;
    el.getValue = createButton.getValue;
    el.setToggle = createButton.setToggle;
    el.getToggle = createButton.getToggle;
    el.setAlwaysUp = createButton.setAlwaysUp;
    el.getAlwaysUp = createButton.getAlwaysUp;

    el._enabled = true;
    el._toggle = false;
    el._value = false;
    el._alwaysUp = false;

    return el;
};

createButton.LEFT = window.moz ? 0 : 1;

createButton.overToolBarButtons = function () {
    var toEl = createButton.getParentToolBarButtons(window.event.toElement);
    var fromEl = createButton.getParentToolBarButtons(window.event.fromElement);
    if (toEl == fromEl || toEl == null) return;

    toEl._over = true;

    if (!toEl._enabled) return;

    createButton.setClassName(toEl);
};

createButton.outToolBarButtons = function () {
    var toEl = createButton.getParentToolBarButtons(window.event.toElement);
    var fromEl = createButton.getParentToolBarButtons(window.event.fromElement);
    if (toEl == fromEl || fromEl == null) return;

    fromEl._over = false;
    fromEl._down = false;

    if (!fromEl._enabled) return;

    createButton.setClassName(fromEl);
};

createButton.downToolBarButtons = function () {
    if (window.event.button != createButton.LEFT) return;

    var el = createButton.getParentToolBarButtons(window.event.srcElement);
    if (el == null) return;

    el._down = true;

    if (!el._enabled) return;

    createButton.setClassName(el);
};

createButton.upToolBarButtons = function () {
    if (window.event.button != createButton.LEFT) return;

    var el = createButton.getParentToolBarButtons(window.event.srcElement);
    if (el == null) return;

    el._down = false;

    if (!el._enabled) return;

    if (el._toggle)
        el.setValue(!el._value);
    else
        createButton.setClassName(el);
};

createButton.clickToolBarButtons = function () {
    var el = createButton.getParentToolBarButtons(window.event.srcElement);
    el.onaction = el.getAttribute("onaction");
    if (el == null || !el._enabled || el.onaction == "" || el.onaction == null) return;

    if (typeof el.onaction == "string")
        el.onaction = new Function("event", el.onaction);

    el.onaction(window.event);
};

createButton.keypressToolBarButtons = function () {
    var el = createButton.getParentToolBarButtons(window.event.srcElement);
    if (el == null || !el._enabled || window.event.keyCode != 13) return;

    el.setValue(!el._value);

    if (el.onaction == null) return;

    if (typeof el.onaction == "string")
        el.onaction = new Function("event", el.onaction);

    el.onaction(window.event);
};

createButton.keydownToolBarButtons = function () {
    var el = createButton.getParentToolBarButtons(window.event.srcElement);
    if (el == null || !el._enabled || window.event.keyCode != 32) return;
    createButton.downToolBarButtons();
};

createButton.keyupToolBarButtons = function () {
    var el = createButton.getParentToolBarButtons(window.event.srcElement);
    if (el == null || !el._enabled || window.event.keyCode != 32) return;
    createButton.upToolBarButtons();

    if (el.onaction == null) return;

    if (typeof el.onaction == "string")
        el.onaction = new Function("event", el.onaction);

    el.onaction(window.event);
};

createButton.focusToolBarButtons = function () {
    var el = createButton.getParentToolBarButtons(window.event.srcElement);
    if (el == null || !el._enabled) return;
    createButton.setClassName(el);
};

createButton.blurToolBarButtons = function () {
    var el = createButton.getParentToolBarButtons(window.event.srcElement);
    if (el == null) return;

    createButton.setClassName(el)
};

createButton.getParentToolBarButtons = function (el) {
    if (el == null) return null;
    if (/ToolBarButtons/.test(el.className))
        return el;
    return createButton.getParentToolBarButtons(el.parentNode);
};

createButton.setClassName = function (el) {
    var over = el._over;
    var down = el._down;
    var focused;
    try {
        focused = (el == document.activeElement && el.tabIndex > 0);
    }
    catch (exc) {
        focused = false;
    }

    if (!el._enabled) {
        if (el._value)
            el.className = "ToolBarButtonsActiveDisabled";
        else
            el.className = el._alwaysUp ? "ToolBarButtonsUpDisabled" : "ToolBarButtonsDisabled";
    }
    else {
        if (el._value) {
            if (over || down || focused)
                el.className = "ToolBarButtonsActiveHover";
            else
                el.className = "ToolBarButtonsActive";
        }
        else {
            if (down)
                el.className = "ToolBarButtonsActiveHover";
            else if (over || el._alwaysUp || focused)
                el.className = "ToolBarButtonsHover";
            else
                el.className = "ToolBarButtons";
        }
    }
};

createButton.setEnabled = function (b) {
    if (this._enabled != b) {
        this._enabled = b;
        createButton.setClassName(this, false, false);
        if (!window.moz) {
            if (b)
                this.innerHTML = this.firstChild.firstChild.innerHTML;
            else
                this.innerHTML = "<span class='ToolBarButtonsDisabledContainer'><span class='ToolBarButtonsDisabledContainer'>" + this.innerHTML + "</span></span>";
        }
    }
};

createButton.getEnabled = function () {
    return this._enabled;
};

createButton.setValue = function (v, bDontTriggerOnChange) {
    if (this._toggle && this._value != v) {
        this._value = v;
        createButton.setClassName(this, false, false);

        this.onchange = this.getAttribute("onchange");

        if (this.onchange == null || this.onchange == "" || bDontTriggerOnChange) return;

        if (typeof this.onchange == "string")
            this.onchange = new Function("", this.onchange);

        this.onchange();
    }
};

createButton.getValue = function () {
    return this._value;
};

createButton.setToggle = function (t) {
    if (this._toggle != t) {
        this._toggle = t;
        if (!t) this.setValue(false);
    }
};

createButton.getToggle = function () {
    return this._toggle;
};

createButton.setAlwaysUp = function (up) {
    if (this._alwaysUp != up) {
        this._alwaysUp = up;
        createButton.setClassName(this, false, false);
    }
};

createButton.getAlwaysUp = function () {
    return this._alwaysUp;
};


/*******************************************/

/*used to filter alphabetically*/
function picked(sourcePage, letter, dontreload) {
    var lastletter = document.getElementById("lastletter").value;
    if (lastletter.length < 1) {
        lastletter = '0';
        document.getElementById("lastletter").value = lastletter
    }

    var el = document.getElementById(lastletter);
    el.className = "ToolBarButtons";
    el.live = '0';

    document.getElementById("lastletter").value = letter;

    var el = document.getElementById(letter);
    el.className = "ToolBarButtonsActive";
    el.live = '1';

    if (!dontreload) {
        document.frames["iframe1"].location.replace(sourcePage + '?Letter=' + letter);
    }
}

/************************************************************/
function pickedPending(sourcePage, letter, dontreload) {

    var lastletter = document.getElementById("lastletter").value;
    if (lastletter.length < 1) {
        lastletter = '0';
        document.getElementById("lastletter").value = lastletter
    }

    var el = document.getElementById(lastletter);
    el.className = "ToolBarButtons";
    el.live = '0';

    document.getElementById("lastletter").value = letter;

    var el = document.getElementById(letter);
    el.className = "ToolBarButtonsActive";
    el.live = '1';

    if (!dontreload) {
        var url = sourcePage + '?Letter=' + letter;
        document.frames["iframe1"].location.replace(url);
    }
}

/************************************************************/
function pickedTrack(req_type, sourcePage, letter, dontreload) {

    var lastletter = document.getElementById("lastletter").value;
    if (lastletter.length < 1) {
        lastletter = '0';
        document.getElementById("lastletter").value = lastletter
    }

    var el = document.getElementById(lastletter);
    el.className = "ToolBarButtons";
    el.live = '0';

    document.getElementById("lastletter").value = letter;

    var el = document.getElementById(letter);
    el.className = "ToolBarButtonsActive";
    el.live = '1';

    if (!dontreload) {
        var url = sourcePage + '?Letter=' + letter + '&req_type=' + req_type;
        document.frames["iframe1"].location.replace(url);
    }
}

function settoall() {
    var lastletter = document.getElementById("lastletter").value;
    var el = document.getElementById(lastletter)
    el.className = "ToolBarButtons";
    el.live = '0';

    var el = document.getElementById('0')
    el.className = "ToolBarButtonsActive";
    el.live = '1';
    document.getElementById("lastletter").value = '0';
}

function viewSF52Pdf(url) {
    launchWin(600, 465, url, 1, window);
}

/***************************************************/
function clearNewRequestForm() {

    var url = "../NewSF52Form.jsp?empId=0";
    document.getElementById("iframe2").src = url;

}