function erase(pos) {
    if (pos >= 0) {
        this.splice(pos, 1);
    }
    else {
        this.splice(0, this.length);
    }
    return this;
}

Array.prototype.erase = erase;

function urlIncQuerystring(str) {
    tmp = str.toString();
    tmp = tmp.toLowerCase();
    ePos = str.indexOf(".jsp");
    sPos = str.lastIndexOf("/", ePos);
    if (ePos && sPos) {
        str = tmp.substring(sPos + 1, tmp.length);
    }
    return unescape(str);
}

function getTFarray() {
    if ((top.opener) && (top.opener.top.frames["applicationLeftFrame"])) {
        tFrame = top.opener.top.frames["applicationLeftFrame"].frames["topFrame"];
    }
    if ((top.frames) && (top.frames["applicationLeftFrame"])) {
        tFrame = top.frames["applicationLeftFrame"].frames["topFrame"];
    }
    if ((window.dialogArguments) && (window.dialogArguments.top.frames["applicationLeftFrame"])) {
        tFrame = window.dialogArguments.top.frames["applicationLeftFrame"].frames["topFrame"];
    }
    if (window.tFrame) {
        return tFrame.popupArray;
    }
    else {
        return false;
    }
}

var aWin = new Array();
var barr = new Array();


function launchWin2(w, h, srcURL, resizable, title) {

//    dhxWins= new dhtmlXWindows();
//    dhtmlxWin = dhxWins.createWindow("launchWinDialog", 0, 0, w, h);
//    dhtmlxWin.attachURL(srcURL);
//    dhtmlxWin.setText(title);
////    launchWinDhtmlxWin.button("park").hide();
//    dhtmlxWin.centerOnScreen();
//    dhtmlxWin.enableAutoViewport(true);
//    if(resizable)
//        dhtmlxWin.allowResize();
//    else
//        dhtmlxWin.denyResize();
}


function launchWin(w, h, srcURL, sizable, obj, scrollbar) {
    aTPWin = getTFarray();

    for (i = 0; i < aWin.length; i++) {
        if ((aWin[i]) && (!aWin[i].closed)) {
            winURL = urlIncQuerystring(aWin[i].document.URL);
            newURL = urlIncQuerystring(srcURL);

            if (winURL.indexOf(newURL) > -1) {
                aWin[i].focus();
                return false;
            }
        }
    }

    if (aTPWin != null) {
        for (i = 0; i < aTPWin.length; i++) {
            if ((aTPWin[i]) && (!aTPWin[i].closed)) {
                winURL = urlIncQuerystring(aTPWin[i].document.URL);
                newURL = urlIncQuerystring(srcURL);

                if (winURL.indexOf(newURL) > -1) {
                    aTPWin[i].focus();
                    return false;
                }
            }
        }
    }

    if (scrollbar == "") {
        scrollbar = 0;
    }
    aPos = aWin.length;
    lPos = (screen.width) ? (screen.width - w) / 2 : 0;
    tPos = (screen.height) ? (screen.height - h) / 2 : 0;
    aWin[aPos] = window.open(srcURL, "", "height=" + h + ", width=" + w + ", left=" + lPos + ", top=" + tPos + ", toolbar=0, location=0,directories=0,status=0,menuBar=0,scrollBars=" + scrollbar + ",resizable=" + sizable);
    if (obj != null && aWin[aPos] != null)
        aWin[aPos].opener = obj;
    aWin[aPos].focus();
    aWin[aPos].owner = document.location.href;
    processBarred(aPos);
}

function processBarred(pos) {
    aTPWin = getTFarray();


    if ((aTPWin != null) && (barr.length > 0)) {
        for (b = 0; b < barr.length; b++) {
            if ((aWin[pos]) && ((!aWin[pos].closed) && (aWin[pos].document.URL.toLowerCase().indexOf(barr[b].toLowerCase()) > -1))) {
                aTPWin[aTPWin.length] = aWin[pos];
                aWin[pos] = null;
                break;
            }
        }
    }

}

function nullOpeners() {
    aTPWin = getTFarray();
    if (aTPWin != null) {
        for (i = 0; i < aTPWin.length; i++) {
            if ((aTPWin[i]) && (!aTPWin[i].closed)) {
                if (aTPWin[i].owner == document.URL) {
                    aTPWin[i].opener = null;
                    aTPWin[i].owner = null;
                }
            }
        }
    }
}

function closeWins() {
    if (aWin.length > 0) {
        nullOpeners();
        for (a = 0; a < aWin.length; a++) {
            if ((aWin[a]) && (!aWin[a].closed)) {
                aWin[a].close();
            }
        }
    }
}

function showPdfForm(reqId, pdfUrl) {

    pdfUrl = pdfUrl + '?requestId=' + reqId;
    launchWin(600, 465, pdfUrl, 1, window);


}

function ShowNotes(reqId, remarksUrl, enforceValue, allowAddition) {

    if (enforceValue == null)
        enforceValue = false;
    if (allowAddition == null)
        allowAddition = true;
    remarksUrl = remarksUrl + '?requestId=' + reqId + '&enforce=' + enforceValue + '&allowAddition=' + allowAddition;
    launchWin(450, 350, remarksUrl, 1, window);

}

function PromptForRejectionComment(formCount, actionId, reqId, remarksUrl, enforceValue) {

    var remarks = document.getElementById("user_remarks").value;
    if (remarks.length < 1 || remarks == 'none') {
        alertDlg(alertpath, 'dvuInformation', "Supplemental Notes need to be added to support your decision. You will be allowed to do so now.", 300, 180, 'dvuOKOnly');
        remarksUrl = remarksUrl + '?requestId=' + reqId + '&submitOnReturn=true&formCount=' + formCount + '&actionId=' + actionId + '&enforce=' + enforceValue;
        launchWin(450, 350, remarksUrl, 1, window);
    } else {
        ProcessForm(formCount, actionId);
    }

}

   
