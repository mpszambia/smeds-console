var ignoreEndSession = false;

var popupArray = new Array;
var haltCloseArray = new Array;
var deletedrag = 0;

function BB_getElement(el) {
    temp = el;
    while ((temp != null) && (temp.tagName != "TABLE")) {
        if (temp.tagName == "TD")el = temp;
        temp = temp.parentElement;
    }
    return el;
}

var LeftApp = "";
var RightApp = "";

function launchApp(side, app_path, popup, width, height, resizeable, pshell) {
    try {
        if (pshell == 1) {
            //app_path="/pam/jsp/protected/shell/Shell.jsp?loc="+app_path;
        }

        var leftframe = null, rightframe = null;

        for (x = 0; x <= parent.frames.length - 1; x++) {
            if (parent.frames[x].name == "applicationLeftFrame")
                leftframe = parent.frames[x].name;
            if (parent.frames[x].name == "applicationRightFrame ")
                rightframe = parent.frames[x].name;
        }


        if ((leftframe != null || rightframe != null) && (popup == 0)) {
            var framesLen = parent.frames.length;
            var openInRight = false;
            var openInLeft = false;
            app_path = app_path.toLowerCase();

            if ((leftframe) && (popup == 0)) {
                LeftAppName = getAppName(parent.frames[leftframe].frames["iframe"].document.location.href, true);
                if (LeftAppName == getAppName(app_path, true))
                    openInLeft = true;
                else if (LeftAppName.indexOf((getAppName(app_path, true) + "?frame=").toString()) != -1)
                    openInLeft = true;
                else
                    openInLeft = false;
            }

            if ((rightframe) && (popup == 0)) {
                RightAppName = getAppName(parent.frames[rightframe].frames["iframe"].document.location.href, true);
                if (RightAppName == getAppName(app_path, true))
                    openInRight = true;
                else if (RightAppName.indexOf((getAppName(app_path, true) + "?frame=").toString()) != -1)
                    openInRight = true;
                else
                    openInRight = false;
            }

            if ((side == 0) && (popup == 0)) {
                if (leftframe == "applicationLeftFrame") {
                    if (openInLeft || openInRight) {
                        if ((openInLeft) && (parent.document.getElementById("applicationLeftFrame").style.visibility == "hidden"))
                            parent.hideFrame("applicationRightFrame ");
                        else if ((openInRight) && (parent.document.getElementById("applicationRightFrame ").style.visibility == "hidden"))
                            parent.hideFrame("applicationLeftFrame");
                        else if (alertDlg(alertpath, 'dvuQuestion', "This application is already running. Would you like to re-load it?", 300, 180, 'dvuYesNo', "", true) == "yes") {
                            if (openInRight)
                                parent.frames[rightframe].frames["iframe"].location.replace(app_path);
                            else if (openInLeft)
                                parent.frames[leftframe].frames["iframe"].location.replace(app_path);
                        }
                    }
                    else {
                        if ((!openInLeft) && (parent.document.getElementById("applicationLeftFrame").style.visibility == "hidden"))
                            parent.hideFrame("applicationRightFrame ");
                        parent.frames[leftframe].frames["iframe"].location.replace(app_path);
                    }
                }
            }
            else if (popup == 0) {
                if (rightframe == "applicationRightFrame ") {
                    if (openInRight || openInLeft) {
                        if ((openInRight) && (parent.document.getElementById("applicationRightFrame ").style.visibility == "hidden"))
                            parent.hideFrame("applicationLeftFrame");
                        else if ((openInLeft) && (parent.document.getElementById("applicationLeftFrame").style.visibility == "hidden"))
                            parent.hideFrame("applicationRightFrame ");
                        else if (alertDlg(alertpath, 'dvuQuestion', "This application is already running. Would you like to re-load it?", 300, 180, 'dvuYesNo', "", true) == "yes") {
                            if (openInRight)
                                parent.frames[rightframe].frames["iframe"].location.replace(app_path);
                            else if (openInLeft)
                                parent.frames[leftframe].frames["iframe"].location.replace(app_path);
                        }
                    }
                    else {
                        if ((!openInRight) && (parent.document.getElementById("applicationRightFrame ").style.visibility == "hidden"))
                            parent.hideFrame("applicationLeftFrame");
                        parent.frames[rightframe].frames["iframe"].location.replace(app_path);
                    }
                }
            }
        }
        else {
            if (popup == 1) {
                LeftPosition = (screen.width) ? (screen.width - width) / 2 : 0;
                TopPosition = (screen.height) ? (screen.height - height) / 2 : 0;

                tmpLen = popupArray.length
                if (!isPopUpOpen(app_path)) {
                    popupArray[tmpLen + 1] = window.open(app_path, "", "width=" + width + ", height=" + height + ", left=" + LeftPosition + ", top=" + TopPosition + ", toolbar=0, location=0, directories=0, status=0, menuBar=0, resizable=" + resizeable + "");
                    popupArray[tmpLen + 1].opener = this.window;
                }
                else
                    popupIssueReload(app_path);
            }
            else if (popup == 2) {
                LeftPosition = (screen.width) ? (screen.width - width) / 2 : 0;
                TopPosition = (screen.height) ? (screen.height - height) / 2 : 0;
                tmpLen = popupArray.length

                if (!isPopUpOpen(app_path)) {
                    popupArray[tmpLen + 1] = window.showModelessDialog(app_path, window, "dialogLeft:" + LeftPosition + ";dialogTop:" + TopPosition + "; dialogHeight: " + height + "px; dialogWidth: " + width + "px; edge: Raised; center: Yes; help: no; resizable: " + resizeable + "; status: no;");
                }
                else
                    popupIssueReload(app_path);
            }
        }
    }
    catch (er) {

    }
    ;
}

function URLDecode(encoded) {
    var plaintext = "";
    var i = 0;
    while (i < (encoded.length - 2)) {
        var ch = encoded.charAt(i);
        if (ch == "+") {
            plaintext += " ";
            i++;
        } else if (ch == "%" && encoded.charAt(i + 1) != "%") {
            plaintext += unescape(encoded.substr(i, 3));
            i += 3;
        } else {
            plaintext += ch;
            i++;
        }
    }
    if (i < encoded.length) {
        plaintext += encoded.substr(i, encoded.length - i);
    }
    return unescape(plaintext);
}

function getAppName(file, incQuery) {
    if (file != "") {
        var tmpfile = file.toString();
        endPos = tmpfile.indexOf(".jsp");
        var startPos = tmpfile.lastIndexOf("/", endPos);
        pageName = "";
    }
    if (endPos && startPos) {
        if (!incQuery) pageName = tmpfile.substring(startPos + 1, endPos + 4);
        else pageName = tmpfile.substring(startPos + 1, tmpfile.length);
    }
    return URLDecode(pageName.toLowerCase());
}

function isPopUpOpen(url) {
    if (url.length > 0) url = url.toString();
    else return false;

    var foundEl = null;
    if ((popupArray) && (popupArray.length > 0)) {
        for (x = 0; x <= popupArray.length; x++) {
            if (popupArray[x] != null) {
                if (!popupArray[x].closed) {
                    if (getAppName(popupArray[x].document.URL) == getAppName(url)) {
                        foundEL = x;
                        popupArray[foundEL].focus();
                        return true;
                    }
                }
            }
        }
        if (!foundEl) return false;
    }
}

function popupIssueReload(url) {
    if (url.length > 0) url = url.toString();
    else return false;

    var foundEl = null;
    if ((popupArray) && (popupArray.length > 0)) {
        for (x = 0; x <= popupArray.length; x++) {
            if (popupArray[x] != null) {
                if (!popupArray[x].closed) {
                    if (getAppName(popupArray[x].document.URL) == getAppName(url)) {
                        foundEL = x;
                        try {
                            popupArray[foundEL].externalReload(url);
                        } catch (er) {
                        }
                        return true;
                    }
                }
            }
        }
        if (!foundEl) return false;
    }
}


Array.prototype.erase = erase;
var IMTimer = null;
var init = true;
var notLoadingChat = true;
var objAsp;

function About() {
    document.body.focus();
    width = 400;
    height = 250;
    win = window.showModalDialog("about.jsp", window, "dialogHeight: " + height + "px; dialogWidth: " + width + "px; status: no; scroll: no; help: no;");

}


function ChangePassword(url) {
    launchWin(500, 180, url, 0, window);
}


function checkIfLoaded() {
    width = 250;
    height = 218;
    IMLeftPosition = (screen.width) ? (screen.width - width) / 2 : 0;
    IMTopPosition = (screen.height) ? (screen.height - height) / 2 : 0;

    if (objAsp.readystate == 4) {
        notLoadingChat = true;
        if (objAsp.responseXML.xml != "") {
            var newChatXML = objAsp.responseXML;
            var lineXML = newChatXML.documentElement.selectNodes("line");
            for (var i = 0; i < lineXML.length; i++) {
                lineNodes = lineXML(i);
                chatText = lineNodes.selectSingleNode("text");
                chatFrom = lineNodes.selectSingleNode("from");
                //chatuserid=lineNodes.selectSingleNode("userid");

                var DlgParam = new Array
                DlgParam[0] = chatText.text
                DlgParam[1] = window;
                DlgParam[2] = IMTopPosition;

                switch (chatFrom.text) {
                    default:
                    {
                        aPos = popupArray.length
                        popupArray[aPos] = window.open("../IM/DisplayIM.asp?userid=" + chatFrom.text, "", " width=250px, height=246px, left=" + IMLeftPosition + ", top=" + IMTopPosition + ", toolbar=0, location=0, directories=0, status=0, menuBar=0, resizable=0");
                        popupArray[aPos].opener = DlgParam;
                        popupArray[aPos].focus();
                    }
                        break;
                }
            }
        }
    }
}


function startDrag(ModuleID) {
    var dragData = window.event.dataTransfer;
    dragData.setData('Text', ModuleID);
    dragData.effectAllowed = 'linkMove';
    dragData.dropEffect = 'move';
    deletedrag = 1;
}


function Refresh() {
    ignoreEndSession = true;
    if ((remWin) && (!remWin.closed))
        remWin.close();

    if ((window.popupArray) && (popupArray.length > 0)) {
        for (x = 0; x < popupArray.length; x++) {
            if ((popupArray[x]) && (!popupArray[x].closed))
                popupArray[x].close();
        }
    }

    closeWins();
    window.onunload = "";
    top.document.location.href = top.document.location.href;
}

function EndSession(signout) {
    window.location.replace("../endSession.jsp");
}


