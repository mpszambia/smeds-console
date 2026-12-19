function eventHandle() {
    var eObj = window.event.srcElement;
    if (eObj.id == objName) {
        window.event.returnValue = false;
        if (waitingWin != null) {
            waitingWin.close();
        }
        eObj.detachEvent(dEventName, eventHandle)
    }
}

var sDialogReturn
function alertDlg(apipath, icon, msg, w, h, btns, snd, rtn) {
    var docTitle = escape(document.title);
    sDialogReturn = "";

    if (w == 0) {
        w = 380;
    }

    if (h == 0) {
        h = 200;
    }
    width = w;
    height = h;

    lPos = (screen.width) / 2 - (width / 2);
    tPos = (screen.height) / 2 - (height / 2);

    var AlertModel = window.showModalDialog(apipath + "?icon=" + icon + "&Msg=" + msg + "&btns=" + btns + "&snd=" + snd + "&appTitle=" + docTitle, window, "dialogLeft:" + lPos + ";dialogTop:" + tPos + "; dialogHeight: " + height + "px; dialogWidth: " + width + "px; edge: Raised; center: Yes; help: no; resizable: no; status: no;");

    if (!AlertModel) {
        if (sDialogReturn && rtn) {
            return sDialogReturn;
        }
    }
}

function validateUploadForm(form) {

    var file = form.file.value;
    if (file.length == 0) {
        alert("Please select a file to upload!");
        return false;
    }
    return true;
}

var waitingWin;
var objName;
var dEventName;

function waitingDlg(apipath, dlgType, msg, w, h, sCloseEvent, objID) {
    var docTitle = document.title;
    objName = objID;
    dEventName = sCloseEvent;
    obj = document.getElementById(objID);
    if (obj != null) {
        obj.attachEvent(sCloseEvent, eventHandle);
    }
    if (w == 0) {
        w = 380;
    }
    if (h == 0) {
        h = 200;
    }
    width = w;
    height = h;

    lPos = (screen.width) / 2 - (width / 2);
    tPos = (screen.height) / 2 - (height / 2);

    return waitingWin = window.showModelessDialog(apipath + "?Msg=" + msg + "&appTitle=" + docTitle + "&dlgType=" + dlgType, window, "dialogLeft:" + lPos + ";dialogTop:" + tPos + "; dialogHeight: " + height + "px; dialogWidth: " + width + "px; edge: Raised; center: Yes; help: no; resizable: no; status: no;");
}

function closeWait() {
    if (waitingWin != null) {
        waitingWin.close();
    }
}