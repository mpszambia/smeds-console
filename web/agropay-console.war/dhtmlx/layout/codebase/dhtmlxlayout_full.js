dhtmlx = function (obj) {
    for (var a in obj)dhtmlx[a] = obj[a];
    return dhtmlx;
};
dhtmlx.extend_api = function (name, map, ext) {
    var t = window[name];
    if (!t)return;
    window[name] = function (obj) {
        if (obj && typeof obj == "object" && !obj.tagName) {
            var that = t.apply(this, (map._init ? map._init(obj) : arguments));
            for (var a in dhtmlx)if (map[a])this[map[a]](dhtmlx[a]);
            for (var a in obj) {
                if (map[a])this[map[a]](obj[a]); else if (a.indexOf("on") == 0) {
                    this.attachEvent(a, obj[a]);
                }
            }
        } else
            var that = t.apply(this, arguments);
        if (map._patch)map._patch(this);
        return that || this;
    };
    window[name].prototype = t.prototype;
    if (ext)dhtmlXHeir(window[name].prototype, ext);
};
dhtmlxAjax = {get: function (url, callback) {
    var t = new dtmlXMLLoaderObject(true);
    t.async = (arguments.length < 3);
    t.waitCall = callback;
    t.loadXML(url)
    return t;
},
    post: function (url, post, callback) {
        var t = new dtmlXMLLoaderObject(true);
        t.async = (arguments.length < 4);
        t.waitCall = callback;
        t.loadXML(url, true, post)
        return t;
    },
    getSync: function (url) {
        return this.get(url, null, true)
    },
    postSync: function (url, post) {
        return this.post(url, post, null, true);
    }};
function dtmlXMLLoaderObject(funcObject, dhtmlObject, async, rSeed) {
    this.xmlDoc = "";
    if (typeof (async) != "undefined")
        this.async = async; else
        this.async = true;
    this.onloadAction = funcObject || null;
    this.mainObject = dhtmlObject || null;
    this.waitCall = null;
    this.rSeed = rSeed || false;
    return this;
};
dtmlXMLLoaderObject.prototype.waitLoadFunction = function (dhtmlObject) {
    var once = true;
    this.check = function () {
        if ((dhtmlObject) && (dhtmlObject.onloadAction != null)) {
            if ((!dhtmlObject.xmlDoc.readyState) || (dhtmlObject.xmlDoc.readyState == 4)) {
                if (!once)return;
                once = false;
                if (typeof dhtmlObject.onloadAction == "function")dhtmlObject.onloadAction(dhtmlObject.mainObject, null, null, null, dhtmlObject);
                if (dhtmlObject.waitCall) {
                    dhtmlObject.waitCall.call(this, dhtmlObject);
                    dhtmlObject.waitCall = null;
                }
            }
        }
    };
    return this.check;
};
dtmlXMLLoaderObject.prototype.getXMLTopNode = function (tagName, oldObj) {
    if (this.xmlDoc.responseXML) {
        var temp = this.xmlDoc.responseXML.getElementsByTagName(tagName);
        if (temp.length == 0 && tagName.indexOf(":") != -1)
            var temp = this.xmlDoc.responseXML.getElementsByTagName((tagName.split(":"))[1]);
        var z = temp[0];
    } else
        var z = this.xmlDoc.documentElement;
    if (z) {
        this._retry = false;
        return z;
    }
    ;
    if ((_isIE) && (!this._retry)) {
        var xmlString = this.xmlDoc.responseText;
        var oldObj = this.xmlDoc;
        this._retry = true;
        this.xmlDoc = new ActiveXObject("Microsoft.XMLDOM");
        this.xmlDoc.async = false;
        this.xmlDoc["loadXM" + "L"](xmlString);
        return this.getXMLTopNode(tagName, oldObj);
    }
    ;
    dhtmlxError.throwError("LoadXML", "Incorrect XML", [
        (oldObj || this.xmlDoc),
        this.mainObject
    ]);
    return document.createElement("DIV");
};
dtmlXMLLoaderObject.prototype.loadXMLString = function (xmlString) {
    {
        try {
            var parser = new DOMParser();
            this.xmlDoc = parser.parseFromString(xmlString, "text/xml");
        } catch (e) {
            this.xmlDoc = new ActiveXObject("Microsoft.XMLDOM");
            this.xmlDoc.async = this.async;
            this.xmlDoc["loadXM" + "L"](xmlString);
        }
    }
    ;
    this.onloadAction(this.mainObject, null, null, null, this);
    if (this.waitCall) {
        this.waitCall();
        this.waitCall = null;
    }
};
dtmlXMLLoaderObject.prototype.loadXML = function (filePath, postMode, postVars, rpc) {
    if (this.rSeed)filePath += ((filePath.indexOf("?") != -1) ? "&" : "?") + "a_dhx_rSeed=" + (new Date()).valueOf();
    this.filePath = filePath;
    if ((!_isIE) && (window.XMLHttpRequest))
        this.xmlDoc = new XMLHttpRequest(); else {
        if (document.implementation && document.implementation.createDocument) {
            this.xmlDoc = document.implementation.createDocument("", "", null);
            this.xmlDoc.onload = new this.waitLoadFunction(this);
            this.xmlDoc.load(filePath);
            return;
        } else
            this.xmlDoc = new ActiveXObject("Microsoft.XMLHTTP");
    }
    ;
    if (this.async)this.xmlDoc.onreadystatechange = new this.waitLoadFunction(this);
    this.xmlDoc.open(postMode ? "POST" : "GET", filePath, this.async);
    if (rpc) {
        this.xmlDoc.setRequestHeader("User-Agent", "dhtmlxRPC v0.1 (" + navigator.userAgent + ")");
        this.xmlDoc.setRequestHeader("Content-type", "text/xml");
    } else if (postMode)this.xmlDoc.setRequestHeader('Content-type', 'application/x-www-form-urlencoded');
    this.xmlDoc.setRequestHeader("X-Requested-With", "XMLHttpRequest");
    this.xmlDoc.send(null || postVars);
    if (!this.async)(new this.waitLoadFunction(this))();
};
dtmlXMLLoaderObject.prototype.destructor = function () {
    this._filterXPath = null;
    this._getAllNamedChilds = null;
    this._retry = null;
    this.async = null;
    this.rSeed = null;
    this.filePath = null;
    this.onloadAction = null;
    this.mainObject = null;
    this.xmlDoc = null;
    this.doXPath = null;
    this.doXPathOpera = null;
    this.doXSLTransToObject = null;
    this.doXSLTransToString = null;
    this.loadXML = null;
    this.loadXMLString = null;
    this.doSerialization = null;
    this.xmlNodeToJSON = null;
    this.getXMLTopNode = null;
    this.setXSLParamValue = null;
    return null;
};
dtmlXMLLoaderObject.prototype.xmlNodeToJSON = function (node) {
    var t = {};
    for (var i = 0; i < node.attributes.length; i++)t[node.attributes[i].name] = node.attributes[i].value;
    t["_tagvalue"] = node.firstChild ? node.firstChild.nodeValue : "";
    for (var i = 0; i < node.childNodes.length; i++) {
        var name = node.childNodes[i].tagName;
        if (name) {
            if (!t[name])t[name] = [];
            t[name].push(this.xmlNodeToJSON(node.childNodes[i]));
        }
    }
    ;
    return t;
};
function callerFunction(funcObject, dhtmlObject) {
    this.handler = function (e) {
        if (!e)e = window.event;
        funcObject(e, dhtmlObject);
        return true;
    };
    return this.handler;
};
function getAbsoluteLeft(htmlObject) {
    return getOffset(htmlObject).left;
};
function getAbsoluteTop(htmlObject) {
    return getOffset(htmlObject).top;
};
function getOffsetSum(elem) {
    var top = 0, left = 0;
    while (elem) {
        top = top + parseInt(elem.offsetTop);
        left = left + parseInt(elem.offsetLeft);
        elem = elem.offsetParent;
    }
    ;
    return {top: top, left: left}
};
function getOffsetRect(elem) {
    var box = elem.getBoundingClientRect();
    var body = document.body;
    var docElem = document.documentElement;
    var scrollTop = window.pageYOffset || docElem.scrollTop || body.scrollTop;
    var scrollLeft = window.pageXOffset || docElem.scrollLeft || body.scrollLeft;
    var clientTop = docElem.clientTop || body.clientTop || 0;
    var clientLeft = docElem.clientLeft || body.clientLeft || 0;
    var top = box.top + scrollTop - clientTop;
    var left = box.left + scrollLeft - clientLeft;
    return {top: Math.round(top), left: Math.round(left) }
};
function getOffset(elem) {
    if (elem.getBoundingClientRect) {
        return getOffsetRect(elem);
    } else {
        return getOffsetSum(elem);
    }
};
function convertStringToBoolean(inputString) {
    if (typeof (inputString) == "string")
        inputString = inputString.toLowerCase();
    switch (inputString) {
        case "1":
        case "true":
        case "yes":
        case "y":
        case 1:
        case true:
            return true;
            break;
        default:
            return false;
    }
};
function getUrlSymbol(str) {
    if (str.indexOf("?") != -1)
        return "&"
    else
        return "?"
};
function dhtmlDragAndDropObject() {
    if (window.dhtmlDragAndDrop)return window.dhtmlDragAndDrop;
    this.lastLanding = 0;
    this.dragNode = 0;
    this.dragStartNode = 0;
    this.dragStartObject = 0;
    this.tempDOMU = null;
    this.tempDOMM = null;
    this.waitDrag = 0;
    window.dhtmlDragAndDrop = this;
    return this;
};
dhtmlDragAndDropObject.prototype.removeDraggableItem = function (htmlNode) {
    htmlNode.onmousedown = null;
    htmlNode.dragStarter = null;
    htmlNode.dragLanding = null;
};
dhtmlDragAndDropObject.prototype.addDraggableItem = function (htmlNode, dhtmlObject) {
    htmlNode.onmousedown = this.preCreateDragCopy;
    htmlNode.dragStarter = dhtmlObject;
    this.addDragLanding(htmlNode, dhtmlObject);
};
dhtmlDragAndDropObject.prototype.addDragLanding = function (htmlNode, dhtmlObject) {
    htmlNode.dragLanding = dhtmlObject;
};
dhtmlDragAndDropObject.prototype.preCreateDragCopy = function (e) {
    if ((e || window.event) && (e || event).button == 2)
        return;
    if (window.dhtmlDragAndDrop.waitDrag) {
        window.dhtmlDragAndDrop.waitDrag = 0;
        document.body.onmouseup = window.dhtmlDragAndDrop.tempDOMU;
        document.body.onmousemove = window.dhtmlDragAndDrop.tempDOMM;
        return false;
    }
    ;
    window.dhtmlDragAndDrop.waitDrag = 1;
    window.dhtmlDragAndDrop.tempDOMU = document.body.onmouseup;
    window.dhtmlDragAndDrop.tempDOMM = document.body.onmousemove;
    window.dhtmlDragAndDrop.dragStartNode = this;
    window.dhtmlDragAndDrop.dragStartObject = this.dragStarter;
    document.body.onmouseup = window.dhtmlDragAndDrop.preCreateDragCopy;
    document.body.onmousemove = window.dhtmlDragAndDrop.callDrag;
    window.dhtmlDragAndDrop.downtime = new Date().valueOf();
    if ((e) && (e.preventDefault)) {
        e.preventDefault();
        return false;
    }
    ;
    return false;
};
dhtmlDragAndDropObject.prototype.callDrag = function (e) {
    if (!e)e = window.event;
    dragger = window.dhtmlDragAndDrop;
    if ((new Date()).valueOf() - dragger.downtime < 100) return;
    if ((e.button == 0) && (_isIE))
        return dragger.stopDrag();
    if (!dragger.dragNode && dragger.waitDrag) {
        dragger.dragNode = dragger.dragStartObject._createDragNode(dragger.dragStartNode, e);
        if (!dragger.dragNode)return dragger.stopDrag();
        dragger.dragNode.onselectstart = function () {
            return false;
        };
        dragger.gldragNode = dragger.dragNode;
        document.body.appendChild(dragger.dragNode);
        document.body.onmouseup = dragger.stopDrag;
        dragger.waitDrag = 0;
        dragger.dragNode.pWindow = window;
        dragger.initFrameRoute();
    }
    ;
    if (dragger.dragNode.parentNode != window.document.body) {
        var grd = dragger.gldragNode;
        if (dragger.gldragNode.old)grd = dragger.gldragNode.old;
        grd.parentNode.removeChild(grd);
        var oldBody = dragger.dragNode.pWindow;
        if (grd.pWindow && grd.pWindow.dhtmlDragAndDrop.lastLanding)grd.pWindow.dhtmlDragAndDrop.lastLanding.dragLanding._dragOut(grd.pWindow.dhtmlDragAndDrop.lastLanding);
        if (_isIE) {
            var div = document.createElement("Div");
            div.innerHTML = dragger.dragNode.outerHTML;
            dragger.dragNode = div.childNodes[0];
        } else
            dragger.dragNode = dragger.dragNode.cloneNode(true);
        dragger.dragNode.pWindow = window;
        dragger.gldragNode.old = dragger.dragNode;
        document.body.appendChild(dragger.dragNode);
        oldBody.dhtmlDragAndDrop.dragNode = dragger.dragNode;
    }
    ;
    dragger.dragNode.style.left = e.clientX + 15 + (dragger.fx
        ? dragger.fx * (-1)
        : 0)
        + (document.body.scrollLeft || document.documentElement.scrollLeft) + "px";
    dragger.dragNode.style.top = e.clientY + 3 + (dragger.fy
        ? dragger.fy * (-1)
        : 0)
        + (document.body.scrollTop || document.documentElement.scrollTop) + "px";
    if (!e.srcElement)var z = e.target; else
        z = e.srcElement;
    dragger.checkLanding(z, e);
};
dhtmlDragAndDropObject.prototype.calculateFramePosition = function (n) {
    if (window.name) {
        var el = parent.frames[window.name].frameElement.offsetParent;
        var fx = 0;
        var fy = 0;
        while (el) {
            fx += el.offsetLeft;
            fy += el.offsetTop;
            el = el.offsetParent;
        }
        ;
        if ((parent.dhtmlDragAndDrop)) {
            var ls = parent.dhtmlDragAndDrop.calculateFramePosition(1);
            fx += ls.split('_')[0] * 1;
            fy += ls.split('_')[1] * 1;
        }
        ;
        if (n)return fx + "_" + fy; else
            this.fx = fx;
        this.fy = fy;
    }
    ;
    return "0_0";
};
dhtmlDragAndDropObject.prototype.checkLanding = function (htmlObject, e) {
    if ((htmlObject) && (htmlObject.dragLanding)) {
        if (this.lastLanding)this.lastLanding.dragLanding._dragOut(this.lastLanding);
        this.lastLanding = htmlObject;
        this.lastLanding = this.lastLanding.dragLanding._dragIn(this.lastLanding, this.dragStartNode, e.clientX,
            e.clientY, e);
        this.lastLanding_scr = (_isIE ? e.srcElement : e.target);
    } else {
        if ((htmlObject) && (htmlObject.tagName != "BODY"))
            this.checkLanding(htmlObject.parentNode, e); else {
            if (this.lastLanding)this.lastLanding.dragLanding._dragOut(this.lastLanding, e.clientX, e.clientY, e);
            this.lastLanding = 0;
            if (this._onNotFound)this._onNotFound();
        }
    }
};
dhtmlDragAndDropObject.prototype.stopDrag = function (e, mode) {
    dragger = window.dhtmlDragAndDrop;
    if (!mode) {
        dragger.stopFrameRoute();
        var temp = dragger.lastLanding;
        dragger.lastLanding = null;
        if (temp)temp.dragLanding._drag(dragger.dragStartNode, dragger.dragStartObject, temp, (_isIE
            ? event.srcElement
            : e.target));
    }
    ;
    dragger.lastLanding = null;
    if ((dragger.dragNode) && (dragger.dragNode.parentNode == document.body))
        dragger.dragNode.parentNode.removeChild(dragger.dragNode);
    dragger.dragNode = 0;
    dragger.gldragNode = 0;
    dragger.fx = 0;
    dragger.fy = 0;
    dragger.dragStartNode = 0;
    dragger.dragStartObject = 0;
    document.body.onmouseup = dragger.tempDOMU;
    document.body.onmousemove = dragger.tempDOMM;
    dragger.tempDOMU = null;
    dragger.tempDOMM = null;
    dragger.waitDrag = 0;
};
dhtmlDragAndDropObject.prototype.stopFrameRoute = function (win) {
    if (win)window.dhtmlDragAndDrop.stopDrag(1, 1);
    for (var i = 0; i < window.frames.length; i++) {
        try {
            if ((window.frames[i] != win) && (window.frames[i].dhtmlDragAndDrop))
                window.frames[i].dhtmlDragAndDrop.stopFrameRoute(window);
        } catch (e) {
        }
    }
    ;
    try {
        if ((parent.dhtmlDragAndDrop) && (parent != window) && (parent != win))
            parent.dhtmlDragAndDrop.stopFrameRoute(window);
    } catch (e) {
    }
};
dhtmlDragAndDropObject.prototype.initFrameRoute = function (win, mode) {
    if (win) {
        window.dhtmlDragAndDrop.preCreateDragCopy();
        window.dhtmlDragAndDrop.dragStartNode = win.dhtmlDragAndDrop.dragStartNode;
        window.dhtmlDragAndDrop.dragStartObject = win.dhtmlDragAndDrop.dragStartObject;
        window.dhtmlDragAndDrop.dragNode = win.dhtmlDragAndDrop.dragNode;
        window.dhtmlDragAndDrop.gldragNode = win.dhtmlDragAndDrop.dragNode;
        window.document.body.onmouseup = window.dhtmlDragAndDrop.stopDrag;
        window.waitDrag = 0;
        if (((!_isIE) && (mode)) && ((!_isFF) || (_FFrv < 1.8)))
            window.dhtmlDragAndDrop.calculateFramePosition();
    }
    ;
    try {
        if ((parent.dhtmlDragAndDrop) && (parent != window) && (parent != win))
            parent.dhtmlDragAndDrop.initFrameRoute(window);
    } catch (e) {
    }
    ;
    for (var i = 0; i < window.frames.length; i++) {
        try {
            if ((window.frames[i] != win) && (window.frames[i].dhtmlDragAndDrop))
                window.frames[i].dhtmlDragAndDrop.initFrameRoute(window, ((!win || mode) ? 1 : 0));
        } catch (e) {
        }
    }
};
var _isFF = false;
var _isIE = false;
var _isOpera = false;
var _isKHTML = false;
var _isMacOS = false;
var _isChrome = false;
if (navigator.userAgent.indexOf('Macintosh') != -1)
    _isMacOS = true;
if (navigator.userAgent.toLowerCase().indexOf('chrome') > -1)
    _isChrome = true;
if ((navigator.userAgent.indexOf('Safari') != -1) || (navigator.userAgent.indexOf('Konqueror') != -1)) {
    var _KHTMLrv = parseFloat(navigator.userAgent.substr(navigator.userAgent.indexOf('Safari') + 7, 5));
    if (_KHTMLrv > 525) {
        _isFF = true;
        var _FFrv = 1.9;
    } else
        _isKHTML = true;
} else if (navigator.userAgent.indexOf('Opera') != -1) {
    _isOpera = true;
    _OperaRv = parseFloat(navigator.userAgent.substr(navigator.userAgent.indexOf('Opera') + 6, 3));
} else if (navigator.appName.indexOf("Microsoft") != -1) {
    _isIE = true;
    if (navigator.appVersion.indexOf("MSIE 8.0") != -1 && document.compatMode != "BackCompat") _isIE = 8;
} else {
    _isFF = true;
    var _FFrv = parseFloat(navigator.userAgent.split("rv:")[1])
}
;
dtmlXMLLoaderObject.prototype.doXPath = function (xpathExp, docObj, namespace, result_type) {
    if (_isKHTML || (!_isIE && !window.XPathResult))
        return this.doXPathOpera(xpathExp, docObj);
    if (_isIE) {
        if (!docObj)if (!this.xmlDoc.nodeName)docObj = this.xmlDoc.responseXML
        else
            docObj = this.xmlDoc;
        if (!docObj)dhtmlxError.throwError("LoadXML", "Incorrect XML", [
            (docObj || this.xmlDoc),
            this.mainObject
        ]);
        if (namespace != null)docObj.setProperty("SelectionNamespaces", "xmlns:xsl='" + namespace + "'");
        if (result_type == 'single') {
            return docObj.selectSingleNode(xpathExp);
        } else {
            return docObj.selectNodes(xpathExp) || new Array(0);
        }
    } else {
        var nodeObj = docObj;
        if (!docObj) {
            if (!this.xmlDoc.nodeName) {
                docObj = this.xmlDoc.responseXML
            } else {
                docObj = this.xmlDoc;
            }
        }
        ;
        if (!docObj)dhtmlxError.throwError("LoadXML", "Incorrect XML", [
            (docObj || this.xmlDoc),
            this.mainObject
        ]);
        if (docObj.nodeName.indexOf("document") != -1) {
            nodeObj = docObj;
        } else {
            nodeObj = docObj;
            docObj = docObj.ownerDocument;
        }
        ;
        var retType = XPathResult.ANY_TYPE;
        if (result_type == 'single')retType = XPathResult.FIRST_ORDERED_NODE_TYPE
        var rowsCol = new Array();
        var col = docObj.evaluate(xpathExp, nodeObj, function (pref) {
            return namespace
        }, retType, null);
        if (retType == XPathResult.FIRST_ORDERED_NODE_TYPE) {
            return col.singleNodeValue;
        }
        ;
        var thisColMemb = col.iterateNext();
        while (thisColMemb) {
            rowsCol[rowsCol.length] = thisColMemb;
            thisColMemb = col.iterateNext();
        }
        ;
        return rowsCol;
    }
};
function _dhtmlxError(type, name, params) {
    if (!this.catches)this.catches = new Array();
    return this;
};
_dhtmlxError.prototype.catchError = function (type, func_name) {
    this.catches[type] = func_name;
};
_dhtmlxError.prototype.throwError = function (type, name, params) {
    if (this.catches[type])return this.catches[type](type, name, params);
    if (this.catches["ALL"])return this.catches["ALL"](type, name, params);
    alert("Error type: " + arguments[0] + "\nDescription: " + arguments[1]);
    return null;
};
window.dhtmlxError = new _dhtmlxError();
dtmlXMLLoaderObject.prototype.doXPathOpera = function (xpathExp, docObj) {
    var z = xpathExp.replace(/[\/]+/gi, "/").split('/');
    var obj = null;
    var i = 1;
    if (!z.length)return [];
    if (z[0] == ".")obj = [docObj]; else if (z[0] == "") {
        obj = (this.xmlDoc.responseXML || this.xmlDoc).getElementsByTagName(z[i].replace(/\[[^\]]*\]/g, ""));
        i++;
    } else
        return [];
    for (i; i < z.length; i++)obj = this._getAllNamedChilds(obj, z[i]);
    if (z[i - 1].indexOf("[") != -1)
        obj = this._filterXPath(obj, z[i - 1]);
    return obj;
};
dtmlXMLLoaderObject.prototype._filterXPath = function (a, b) {
    var c = new Array();
    var b = b.replace(/[^\[]*\[\@/g, "").replace(/[\[\]\@]*/g, "");
    for (var i = 0; i < a.length; i++)if (a[i].getAttribute(b))
        c[c.length] = a[i];
    return c;
};
dtmlXMLLoaderObject.prototype._getAllNamedChilds = function (a, b) {
    var c = new Array();
    if (_isKHTML)b = b.toUpperCase();
    for (var i = 0; i < a.length; i++)for (var j = 0; j < a[i].childNodes.length; j++) {
        if (_isKHTML) {
            if (a[i].childNodes[j].tagName && a[i].childNodes[j].tagName.toUpperCase() == b)
                c[c.length] = a[i].childNodes[j];
        } else if (a[i].childNodes[j].tagName == b)c[c.length] = a[i].childNodes[j];
    }
    ;
    return c;
};
function dhtmlXHeir(a, b) {
    for (var c in b)if (typeof (b[c]) == "function")
        a[c] = b[c];
    return a;
};
function dhtmlxEvent(el, event, handler) {
    if (el.addEventListener)el.addEventListener(event, handler, false); else if (el.attachEvent)el.attachEvent("on" + event, handler);
};
dtmlXMLLoaderObject.prototype.xslDoc = null;
dtmlXMLLoaderObject.prototype.setXSLParamValue = function (paramName, paramValue, xslDoc) {
    if (!xslDoc)xslDoc = this.xslDoc

    if (xslDoc.responseXML)xslDoc = xslDoc.responseXML;
    var item =
        this.doXPath("/xsl:stylesheet/xsl:variable[@name='" + paramName + "']", xslDoc,
            "http:/\/www.w3.org/1999/XSL/Transform", "single");
    if (item != null)item.firstChild.nodeValue = paramValue
};
dtmlXMLLoaderObject.prototype.doXSLTransToObject = function (xslDoc, xmlDoc) {
    if (!xslDoc)xslDoc = this.xslDoc;
    if (xslDoc.responseXML)xslDoc = xslDoc.responseXML

    if (!xmlDoc)xmlDoc = this.xmlDoc;
    if (xmlDoc.responseXML)xmlDoc = xmlDoc.responseXML


    if (!_isIE) {
        if (!this.XSLProcessor) {
            this.XSLProcessor = new XSLTProcessor();
            this.XSLProcessor.importStylesheet(xslDoc);
        }
        ;
        var result = this.XSLProcessor.transformToDocument(xmlDoc);
    } else {
        var result = new ActiveXObject("Msxml2.DOMDocument.3.0");
        try {
            xmlDoc.transformNodeToObject(xslDoc, result);
        } catch (e) {
            result = xmlDoc.transformNode(xslDoc);
        }
    }
    ;
    return result;
};
dtmlXMLLoaderObject.prototype.doXSLTransToString = function (xslDoc, xmlDoc) {
    var res = this.doXSLTransToObject(xslDoc, xmlDoc);
    if (typeof(res) == "string")
        return res;
    return this.doSerialization(res);
};
dtmlXMLLoaderObject.prototype.doSerialization = function (xmlDoc) {
    if (!xmlDoc)xmlDoc = this.xmlDoc;
    if (xmlDoc.responseXML)xmlDoc = xmlDoc.responseXML
    if (!_isIE) {
        var xmlSerializer = new XMLSerializer();
        return xmlSerializer.serializeToString(xmlDoc);
    } else
        return xmlDoc.xml;
};
dhtmlxEventable = function (obj) {
    obj.attachEvent = function (name, catcher, callObj) {
        name = 'ev_' + name.toLowerCase();
        if (!this[name])this[name] = new this.eventCatcher(callObj || this);
        return(name + ':' + this[name].addEvent(catcher));
    };
    obj.callEvent = function (name, arg0) {
        name = 'ev_' + name.toLowerCase();
        if (this[name])return this[name].apply(this, arg0);
        return true;
    };
    obj.checkEvent = function (name) {
        return (!!this['ev_' + name.toLowerCase()])
    };
    obj.eventCatcher = function (obj) {
        var dhx_catch = [];
        var z = function () {
            var res = true;
            for (var i = 0; i < dhx_catch.length; i++) {
                if (dhx_catch[i] != null) {
                    var zr = dhx_catch[i].apply(obj, arguments);
                    res = res && zr;
                }
            }
            ;
            return res;
        };
        z.addEvent = function (ev) {
            if (typeof (ev) != "function")
                ev = eval(ev);
            if (ev)return dhx_catch.push(ev) - 1;
            return false;
        };
        z.removeEvent = function (id) {
            dhx_catch[id] = null;
        };
        return z;
    };
    obj.detachEvent = function (id) {
        if (id != false) {
            var list = id.split(':');
            this[list[0]].removeEvent(list[1]);
        }
    };
    obj.detachAllEvents = function () {
        for (var name in this) {
            if (name.indexOf("ev_") == 0)
                delete this[name];
        }
    }
};
function dhtmlXLayoutPanel() {
};
function dhtmlXLayoutObject(base, view, skin) {
    if (!window.dhtmlXContainer) {
        alert(this.i18n.dhxcontalert);
        return;
    }
    ;
    var that = this;
    this._autodetectSkin = function () {
        var t = document.createElement("DIV");
        t.className = "dhxlayout_skin_detect";
        if (document.body.childNodes.length > 0)document.body.insertBefore(t, document.body.childNodes[0]); else document.body.appendChild(t);
        var w = t.offsetWidth;
        document.body.removeChild(t);
        t = null;
        if (w == 199)return "dhx_skyblue";
        if (w == 299)return "dhx_blue";
        if (w == 399)return "dhx_black";
        if (w == 499)return "dhx_web";
        return "dhx_skyblue";
    };
    this.skin = (skin != null ? skin : this._autodetectSkin());
    this.setSkin = function (skin) {
        if (!this.skinParams[skin])return;
        this.skin = skin;
        this._CPanelHeight = this.skinParams[this.skin]["cpanel_height"];
        this._collapsedW = this.skinParams[this.skin]["cpanel_collapsed_width"];
        this._collapsedH = this.skinParams[this.skin]["cpanel_collapsed_height"];
        this.tpl.className = "dhtmlxLayoutPolyContainer_" + this.skin + (this._r ? " dhxlayout_rtl" : "");
        this.sizer.className = "dhxLayout_Sizer_" + this.skin;
        if (this.dhxWins)this.dhxWins.setSkin(this.skin);
        for (var a in this.polyObj)this.polyObj[a].skin = this.skin;
        this.base.skin = this.skin;
        this._fixIcons();
        this.setSizes();
    };
    this._dblClickTM = 200;
    this._mTop = 0;
    this._mBottom = 0;
    if (typeof(base) == "string") {
        base = document.getElementById(base);
    }
    ;
    if ((base._isWindow == true || base._isCell) && !this.base) {
        if (base._isCell && base.attachLayout)return base.attachLayout(view, skin);
        if (base.isWindow)return base.attachLayout(view, skin);
        this.base = base;
    }
    ;
    if (base == document.body && !this.base) {
        document.body.style.overflow = "hidden";
    }
    ;
    if ((typeof(base) == "object" || base == document.body) && !this.base) {
        var contObj = document.createElement("DIV");
        contObj.className = "dhxcont_global_layout_area";
        base.appendChild(contObj);
        base._isLayout = true;
        this.cont = new dhtmlXContainer(base);
        this.cont.setContent(contObj);
        if (base == document.body) {
            if (this.skin == "dhx_skyblue") {
                this.cont.obj._offsetTop = 2;
                this.cont.obj._offsetLeft = 2;
                this.cont.obj._offsetHeight = -4;
                this.cont.obj._offsetWidth = -4;
            }
            ;
            if (this.skin == "dhx_web") {
                this.cont.obj._offsetTop = 9;
                this.cont.obj._offsetLeft = 9;
                this.cont.obj._offsetHeight = -18;
                this.cont.obj._offsetWidth = -18;
            }
            ;
            document.body.className += " dhxlayout_fullscreened";
        }
        ;
        base.adjustContent(base, this._mTop, null, null, this._mBottom);
        this.base = document.createElement("DIV");
        this.base.style.overflow = "hidden";
        this.base.style.position = "absolute";
        this.base.style.left = "0px";
        this.base.style.top = "0px";
        this.base.style.width = contObj.childNodes[0].style.width;
        this.base.style.height = contObj.childNodes[0].style.height;
        contObj.childNodes[0].appendChild(this.base);
        if (base == document.body) {
            this._tmTime = null;
            this._lw = null;
            this._doOnResizeStart = function () {
                if (this._lw != document.documentElement.clientHeight) {
                    window.clearTimeout(this._tmTime);
                    this._tmTime = window.setTimeout(function () {
                        that._doOnResizeEnd();
                    }, 200);
                }
                ;
                this._lw = document.documentElement.clientHeight;
            };
            this._doOnResizeEnd = function () {
                var dim = this._defineWindowMinDimension(this.base, true);
                document.body.setMinContentSize(dim[1], dim[2]);
                document.body.adjustContent(document.body, 0);
                this.setSizes(false);
            };
            if (_isIE) {
                window.attachEvent("onresize", that._doOnResizeStart);
            } else {
                window.addEventListener("resize", that._doOnResizeStart, false);
            }
        }
    }
    ;
    this.items = new Array();
    this.cells = function (id) {
        if (this.polyObj[id] != null) {
            return this.polyObj[id];
        }
        ;
        return null;
    };
    this.getIdByIndex = function (ind) {
        if (ind < 0)return null;
        if (ind >= this.items.length)return null;
        return this.items[ind]._idd;
    };
    this.getIndexById = function (id) {
        if (this.cells(id) != null) return this.cells(id).getIndex();
        return null;
    };
    this.imagePath = dhtmlx.image_path || "codebase/imgs/";
    this.setImagePath = function (path) {
        this.imagePath = path;
    };
    this.polyObj = {};
    this.sepHor = new Array();
    this.sepVer = new Array();
    this._layoutView = (view != null ? String(view).toUpperCase() : "3E");
    this._minWidth = 40;
    this._minHeight = 40;
    this._CPanelBtnsWidth = 32;
    this.skinParams = {"dhx_black": {"hor_sep_height": 5, "ver_sep_width": 5, "cpanel_height": 34, "cpanel_collapsed_width": 18, "cpanel_collapsed_height": 18},
        "dhx_blue": {"hor_sep_height": 5, "ver_sep_width": 5, "cpanel_height": 34, "cpanel_collapsed_width": 18, "cpanel_collapsed_height": 18},
        "dhx_skyblue": {"hor_sep_height": 5, "ver_sep_width": 5, "cpanel_height": 26, "cpanel_collapsed_width": 18, "cpanel_collapsed_height": 18},

        "dhx_web": {"hor_sep_height": 9, "ver_sep_width": 9, "cpanel_height": 27, "cpanel_collapsed_width": 18, "cpanel_collapsed_height": 18, "cell_pading_max": 1, "cell_pading_min": 0}};
    this._CPanelHeight = this.skinParams[this.skin]["cpanel_height"];
    this._collapsedW = this.skinParams[this.skin]["cpanel_collapsed_width"];
    this._collapsedH = this.skinParams[this.skin]["cpanel_collapsed_height"];
    this.tpl = document.createElement("TABLE");
    this.tpl.dir = "ltr";
    this.tpl.className = "dhtmlxLayoutPolyContainer_" + this.skin;
    this.tpl.cellSpacing = 0;
    this.tpl.cellPadding = 0;
    var bd = document.createElement("TBODY");
    this.tpl.appendChild(bd);
    this.tpl.border = 0;
    this.tplSizes = {};
    this._effects = {"collapse": false, "resize": false, "highlight": true };
    this.sizer = document.createElement("DIV");
    this.sizer.className = "dhxLayout_Sizer_" + this.skin;
    this.sizer.style.display = "none";
    document.body.appendChild(this.sizer);
    this._attachSizer = function (obj) {
        that.sizer.style.left = getAbsoluteLeft(obj) + "px";
        that.sizer.style.top = getAbsoluteTop(obj) + "px";
        that.sizer.style.width = obj.offsetWidth + "px";
        that.sizer.style.height = obj.offsetHeight + "px";
        if (that._sizerML != null)that.sizer.style.marginLeft = that._sizerML + "px";
        if (that._sizerMT != null)that.sizer.style.marginTop = that._sizerMT + "px";
        that.sizer.style.display = "";
        that.sizer.className = "dhxLayout_Sizer_" + that.skin;
        if (obj._dir != null) {
            that.sizer.className += " " + (obj._dir == "hor" ? "dhxCursorNResize" : "dhxCursorWResize");
        }
    };
    this.listViews = function () {
        var views = new Array();
        for (var a in this.tplData) {
            views[views.length] = a;
        }
        ;
        return views;
    };
    this._init = function () {
        this.obj = document.createElement("DIV");
        this.obj.className = "dhtmlxLayoutObject";
        this.base.appendChild(this.obj);
        this.obj.appendChild(this.tpl);
        this.w = this.obj.offsetWidth;
        this.h = this.obj.offsetHeight;
        this._xmlLoader.loadXMLString(this.tplData[this._layoutView] != null ? this.tplData[this._layoutView] : this.tplData["3E"]);
        this._initWindows();
    };
    this._autoHor = new Array();
    this._autoVer = new Array();
    this._dimension = new Array(320, 200);
    this._rowsRatio = 100;
    this._colsRatio = 100;
    this._xmlParser = function () {
        var tableDataH = new Array();
        var tableDataV = new Array();
        var tableSeps = {};
        var root = this.getXMLTopNode("layout");
        for (var q = 0; q < root.childNodes.length; q++) {
            if (root.childNodes[q].tagName == "row") {
                var row = root.childNodes[q];
                var tr = document.createElement("TR");
                that.tpl.childNodes[0].appendChild(tr);
                for (var w = 0; w < row.childNodes.length; w++) {
                    if (row.childNodes[w].tagName == "cell") {
                        var cell = row.childNodes[w];
                        var td = document.createElement("TD");
                        td._dir = "null";
                        if (cell.getAttribute("obj") != null) {
                            var obj = cell.getAttribute("obj");
                            var wh = String(cell.getAttribute("wh")).split(",");
                            var f = isNaN(wh[0]);
                            var tdW = (isNaN(wh[0]) ? parseInt(that.polyObj[wh[0]].style.width) : 0);
                            for (var q1 = 0; q1 < tableDataH.length; q1++) {
                                for (var w1 = 0; w1 < tableDataH[q1].length; w1++) {
                                    if (tableDataH[q1][w1] == obj) {
                                        if (!f) {
                                            f = true;
                                            var mw = that.base.offsetWidth - tableSeps[obj][0] * that.skinParams[that.skin]["ver_sep_width"];
                                            for (var r = 0; r < tableDataH[q1].length; r++) {
                                                if (!isNaN(tableDataH[q1][r])) {
                                                    mw -= tableDataH[q1][r];
                                                    wh[0] -= 1;
                                                }
                                            }
                                            ;
                                            tdW = Math.ceil(mw / wh[0]);
                                        }
                                        ;
                                        tableDataH[q1][w1] = tdW;
                                    }
                                }
                            }
                            ;
                            td.style.width = tdW + "px";
                            var f = isNaN(wh[1]);
                            var tdH = (isNaN(wh[1]) ? parseInt(that.polyObj[wh[1]].style.height) : 0);
                            for (var q1 = 0; q1 < tableDataV.length; q1++) {
                                for (var w1 = 0; w1 < tableDataV[q1].length; w1++) {
                                    if (tableDataV[q1][w1] == obj) {
                                        if (!f) {
                                            f = true;
                                            var mh = that.base.offsetHeight - tableSeps[obj][1] * that.skinParams[that.skin]["hor_sep_height"];
                                            for (var r = 0; r < tableDataV.length; r++) {
                                                if (!isNaN(tableDataV[r][w1])) {
                                                    mh -= tableDataV[r][w1];
                                                    wh[1] -= 1;
                                                }
                                            }
                                            ;
                                            tdH = Math.ceil(mh / wh[1]);
                                        }
                                        ;
                                        tableDataV[q1][w1] = tdH;
                                    }
                                }
                            }
                            ;
                            td.style.height = tdH + "px";
                            td.className = "dhtmlxLayoutSinglePoly";
                            td.innerHTML = "";
                            td._minW = (cell.getAttribute("minWidth") != null ? Number(cell.getAttribute("minWidth")) : that._minWidth);
                            td._minH = (cell.getAttribute("minHeight") != null ? Number(cell.getAttribute("minHeight")) : that._minHeight);
                            td._initCPanel = (cell.getAttribute("cpanel") != null ? (cell.getAttribute("cpanel") == "false" ? false : true) : true);
                            td._resize = cell.getAttribute("resize");
                            var rd = String(cell.getAttribute("neighbors")).split(";");
                            for (var e = 0; e < rd.length; e++) {
                                var p = String(rd[e]).split(",");
                                if (p.length > 1) {
                                    rd[e] = p;
                                }
                            }
                            ;
                            td._rowData = rd;
                            that.polyObj[obj] = td;
                        }
                        ;
                        if (cell.getAttribute("sep") != null) {
                            var sep = cell.getAttribute("sep");
                            if (sep == "hor") {
                                td.className = "dhtmlxLayoutPolySplitterHor";
                                td._dir = "hor";
                                var top = cell.getAttribute("top").split(";");
                                for (var e = 0; e < top.length; e++) {
                                    var p = String(top[e]).split(",");
                                    if (p.length > 1) {
                                        top[e] = p;
                                    }
                                }
                                ;
                                td._top = top;
                                var bottom = cell.getAttribute("bottom").split(";");
                                for (var e = 0; e < bottom.length; e++) {
                                    var p = String(bottom[e]).split(",");
                                    if (p.length > 1) {
                                        bottom[e] = p;
                                    }
                                }
                                ;
                                td._bottom = bottom;
                                that.sepHor[that.sepHor.length] = td;
                            } else {
                                td.className = "dhtmlxLayoutPolySplitterVer";
                                td._dir = "ver";
                                var left = cell.getAttribute("left").split(";");
                                for (var e = 0; e < left.length; e++) {
                                    var p = String(left[e]).split(",");
                                    if (p.length > 1) {
                                        left[e] = p;
                                    }
                                }
                                ;
                                td._left = left;
                                var right = cell.getAttribute("right").split(";");
                                for (var e = 0; e < right.length; e++) {
                                    var p = String(right[e]).split(",");
                                    if (p.length > 1) {
                                        right[e] = p;
                                    }
                                }
                                ;
                                td._right = right;
                                that.sepVer[that.sepVer.length] = td;
                            }
                            ;
                            td._dblClick = cell.getAttribute("dblclick");
                            td._isSep = true;
                            td.innerHTML = "&nbsp;";
                        }
                        ;
                        if (cell.getAttribute("colspan") != null) {
                            td.colSpan = cell.getAttribute("colspan");
                        }
                        ;
                        if (cell.getAttribute("rowspan") != null) {
                            td.rowSpan = cell.getAttribute("rowspan");
                        }
                        ;
                        tr.appendChild(td);
                    }
                }
            }
            ;
            if (root.childNodes[q].tagName == "autosize") {
                that._autoHor = (root.childNodes[q].getAttribute("hor")).split(";");
                that._autoVer = (root.childNodes[q].getAttribute("ver")).split(";");
                that._totalCols = root.childNodes[q].getAttribute("cols");
                that._totalRows = root.childNodes[q].getAttribute("rows");
                that._dimension[0] = that._totalCols * that._colsRatio;
                that._dimension[1] = that._totalRows * that._rowsRatio;
            }
            ;
            if (root.childNodes[q].tagName == "table") {
                var data = root.childNodes[q].getAttribute("data");
                var r = String(data).split(";");
                for (var q1 = 0; q1 < r.length; q1++) {
                    tableDataH[q1] = new Array();
                    tableDataV[q1] = new Array();
                    var c = String(r[q1]).split(",");
                    for (var w1 = 0; w1 < c.length; w1++) {
                        tableDataH[q1][w1] = c[w1];
                        tableDataV[q1][w1] = c[w1];
                        if (tableSeps[c[w1]] == null) {
                            tableSeps[c[w1]] = new Array(0, 0);
                        }
                    }
                }
                ;
                for (var a in tableSeps) {
                    var f = false;
                    for (var q1 = 0; q1 < tableDataH.length; q1++) {
                        for (var w1 = 0; w1 < tableDataH[q1].length; w1++) {
                            if (tableDataH[q1][w1] == a && !f) {
                                f = true;
                                for (var e1 = 0; e1 < tableDataH[q1].length; e1++) {
                                    if (tableDataH[q1][e1] != a)tableSeps[a][0]++;
                                }
                                ;
                                for (var e1 = 0; e1 < tableDataH.length; e1++) {
                                    if (tableDataH[e1][w1] != a)tableSeps[a][1]++;
                                }
                            }
                        }
                    }
                }
            }
        }
        ;
        tableDataH = null;
        tableDataV = null;
        that._buildSurface();
        this.destructor();
    };
    this._xmlLoader = new dtmlXMLLoaderObject(this._xmlParser, window);
    this.listAutoSizes = function () {
        var hor = this._availAutoSize[this._layoutView + "_hor"];
        var ver = this._availAutoSize[this._layoutView + "_ver"];
        var currentHor = (this._autoHor).join(";");
        var currentVer = (this._autoVer).join(";");
        return new Array(currentHor, currentVer, hor, ver);
    };
    this.setAutoSize = function (hor, ver) {
        if (hor != null) {
            var allow = false;
            var data = this._availAutoSize[this._layoutView + "_hor"];
            for (var q = 0; q < data.length; q++) {
                allow = allow || (data[q] == hor);
            }
            ;
            if (allow == true) {
                this._autoHor = hor.split(";");
            }
        }
        ;
        if (ver != null) {
            var allow = false;
            var data = this._availAutoSize[this._layoutView + "_ver"];
            for (var q = 0; q < data.length; q++) {
                allow = allow || (data[q] == ver);
            }
            ;
            if (allow == true) {
                this._autoVer = ver.split(";");
            }
        }
    };
    this._buildSurface = function () {
        for (var r = 0; r < this.tpl.childNodes[0].childNodes.length; r++) {
            var tr = this.tpl.childNodes[0].childNodes[r];
            for (var c = 0; c < tr.childNodes.length; c++) {
                var td = tr.childNodes[c];
                var that = this;
                if (!td._isSep) {
                    td._isCell = true;
                    td.skin = this.skin;
                    td.getId = function () {
                        return this._idd;
                    };
                    td.getIndex = function () {
                        return this._ind;
                    };
                    td.showHeader = function () {
                        that.showPanel(this._idd);
                    };
                    td.hideHeader = function () {
                        that.hidePanel(this._idd);
                    };
                    td.isHeaderVisible = function () {
                        return that.isPanelVisible(this._idd);
                    };
                    td.setText = function (text) {
                        that.setText(this._idd, text);
                    };
                    td.getText = function () {
                        return that.getText(this._idd);
                    };
                    td.expand = function () {
                        if (!that._isCollapsed(this._idd)) return;
                        that._expand(this._idd, "hide");
                    };
                    td.collapse = function () {
                        if (that._isCollapsed(this._idd)) return;
                        that._collapse(this._idd, "hide");
                    };
                    td.isCollapsed = function () {
                        return that._isCollapsed(this._idd);
                    };
                    td.dock = function () {
                        if (!that._isCollapsed(this._idd)) return;
                        that._expand(this._idd, "dock");
                        that.dockWindow(this._idd);
                    };
                    td.undock = function () {
                        if (that._isCollapsed(this._idd)) return;
                        that.unDockWindow(this._idd);
                        that._collapse(this._idd, "dock");
                    };
                    td.setWidth = function (width) {
                        if (!Number(width)) return;
                        that._setWidth(this._idd, width);
                    };
                    td.getWidth = function () {
                        return parseInt(this.style.width);
                    };
                    td.setHeight = function (height) {
                        if (!Number(height)) return;
                        that._setHeight(this._idd, height);
                    };
                    td.getHeight = function () {
                        return parseInt(this.style.height);
                    };
                    td.fixSize = function (width, height) {
                        that._fixSize(this._idd, width, height);
                    };
                    td.progressOn = function () {
                        that._progressControl(this._idd, true);
                    };
                    td.progressOff = function () {
                        that._progressControl(this._idd, false);
                    };
                    td._doOnAttachMenu = function () {
                        this.adjustContent(this.childNodes[0], (this._noHeader ? 0 : that.skinParams[that.skin]["cpanel_height"]));
                        this.updateNestedObjects();
                    };
                    td._doOnAttachToolbar = function () {
                        this.adjustContent(this.childNodes[0], (this._noHeader ? 0 : that.skinParams[that.skin]["cpanel_height"]));
                        this.updateNestedObjects();
                    };
                    td._doOnAttachStatusBar = function () {
                        this.adjustContent(this.childNodes[0], (this._noHeader ? 0 : that.skinParams[that.skin]["cpanel_height"]));
                        this.updateNestedObjects();
                    };
                    td._doOnFrameContentLoaded = function () {
                        that.callEvent("onContentLoaded", [this._idd]);
                    };
                    td._doOnResize = function () {
                        this.adjustContent(this.childNodes[0], (this._noHeader ? 0 : that.skinParams[that.skin]["cpanel_height"]));
                        this.updateNestedObjects();
                    };
                    td._redraw = function () {
                    };
                    td.showArrow = function () {
                        this.childNodes[0].childNodes[0].childNodes[4].style.display = "";
                    };
                    td.hideArrow = function () {
                        this.childNodes[0].childNodes[0].childNodes[4].style.display = "none";
                    };
                    td.isArrowVisible = function () {
                        return (this.childNodes[0].childNodes[0].childNodes[4].style.display != "none");
                    }
                }
                ;
                if (td._dir == "ver") {
                    td.onselectstart = function (e) {
                        e = e || event;
                        e.returnValue = false;
                    };
                    td.onmousedown = function (e) {
                        e = e || event;
                        if (!this._lastClick) {
                            this._lastClick = new Date().getTime();
                        } else {
                            var t = this._lastClick;
                            this._lastClick = new Date().getTime();
                            if (t + that._dblClickTM >= this._lastClick) {
                                if (that._doOnDoubleClick(this) === true) return;
                            }
                        }
                        ;
                        var p = that._findDockCellsVer(this);
                        that._resAreaData = new Array();
                        if (p[0] != null && p[1] != null) {
                            if (String(document.body.className).search("dhxCursorWResize") == -1) {
                                document.body.className += " dhxCursorWResize";
                            }
                            ;
                            that._resObj = this;
                            that._anyExpL = p[0];
                            that._anyExpR = p[1];
                            that._collectResAreaData(p);
                            that._resX = e.clientX;
                            if (that._effects["resize"] == false) {
                                that._attachSizer(this);
                                that.sizer._leftXStart = parseInt(that.sizer.style.left);
                                var objLeft = that.polyObj[that._anyExpL[0]];
                                that._resXMaxWidthLeft = parseInt(objLeft.style.width) - that._minWidth;
                                var objRight = that.polyObj[that._anyExpR[0]];
                                that._resXMaxWidthRight = parseInt(objRight.style.width) - that._minWidth;
                                if (that._alterSizes.length > 0) {
                                    for (var q = 0; q < that._alterSizes.length; q++) {
                                        for (var w = 0; w < that._anyExpL.length; w++) {
                                            if (that._alterSizes[q][0] == that._anyExpL[w]) {
                                                var newVal = that._resXMaxWidthLeft = parseInt(objLeft.style.width) - that._alterSizes[q][1];
                                                if (newVal < that._resXMaxWidthLeft) {
                                                    that._resXMaxWidthLeft = newVal;
                                                }
                                            }
                                        }
                                        ;
                                        for (var w = 0; w < that._anyExpR.length; w++) {
                                            if (that._alterSizes[q][0] == that._anyExpR[w]) {
                                                newVal = parseInt(objRight.style.width) - that._alterSizes[q][1];
                                                if (newVal < that._resXMaxWidthRight) {
                                                    that._resXMaxWidthRight = newVal;
                                                }
                                            }
                                        }
                                    }
                                }
                                ;
                                that._resXStart = that._resX;
                            }
                            ;
                            that._resFunc = that._resizeVer;
                            that._showCovers();
                        }
                    };
                    td.onmouseup = function () {
                        if (that._effects["resize"] == true) {
                            that._resizeStop();
                            that._anyExpL = null;
                            that._anyExpR = null;
                        }
                    }
                }
                ;
                if (td._dir == "hor") {
                    td.onselectstart = function (e) {
                        e = e || event;
                        e.returnValue = false;
                    };
                    td.onmousedown = function (e) {
                        e = e || event;
                        if (!this._lastClick) {
                            this._lastClick = new Date().getTime();
                        } else {
                            var t = this._lastClick;
                            this._lastClick = new Date().getTime();
                            if (t + that._dblClickTM >= this._lastClick) {
                                if (that._doOnDoubleClick(this) === true) return;
                            }
                        }
                        ;
                        var p = that._findDockCellsHor(this);
                        that._resAreaData = new Array();
                        if (p[0] != null && p[1] != null) {
                            if (String(document.body.className).search("dhxCursorNResize") == -1) {
                                document.body.className += " dhxCursorNResize";
                            }
                            ;
                            that._resObj = this;
                            that._anyExpT = p[0];
                            that._anyExpB = p[1];
                            that._collectResAreaData(p);
                            that._resY = e.clientY;
                            if (that._effects["resize"] == false) {
                                that._attachSizer(this);
                                that.sizer._topYStart = parseInt(that.sizer.style.top);
                                var objTop = that.polyObj[that._anyExpT[0]];
                                that._resYMaxHeightTop = parseInt(objTop.style.height) - that._minHeight;
                                var objBottom = that.polyObj[that._anyExpB[0]];
                                that._resYMaxHeightBottom = parseInt(objBottom.style.height) - that._minHeight;
                                if (that._alterSizes.length > 0) {
                                    for (var q = 0; q < that._alterSizes.length; q++) {
                                        for (var w = 0; w < that._anyExpT.length; w++) {
                                            if (that._alterSizes[q][0] == that._anyExpT[w]) {
                                                var newVal = parseInt(objTop.style.height) - that._alterSizes[q][2] - (objTop.childNodes[0].style.display != "none" ? that.skinParams[that.skin]["cpanel_height"] : 0);
                                                if (newVal < that._resYMaxHeightTop) {
                                                    that._resYMaxHeightTop = newVal;
                                                }
                                            }
                                        }
                                        ;
                                        for (var w = 0; w < that._anyExpB.length; w++) {
                                            if (that._alterSizes[q][0] == that._anyExpB[w]) {
                                                var newVal = parseInt(objBottom.style.height) - that._alterSizes[q][2] - (objBottom.childNodes[0].style.display != "none" ? that.skinParams[that.skin]["cpanel_height"] : 0);
                                                if (newVal < that._resYMaxHeightBottom) {
                                                    that._resYMaxHeightBottom = newVal;
                                                }
                                            }
                                        }
                                    }
                                }
                                ;
                                that._resYStart = that._resY;
                            }
                            ;
                            that._resFunc = that._resizeHor;
                            that._showCovers();
                        }
                    };
                    td.onmouseup = function () {
                        if (that._effects["resize"] == true) {
                            that._resizeStop();
                            that._anyExpT = null;
                            that._anyExpB = null;
                        }
                    }
                }
            }
        }
        ;
        for (var a in this.polyObj) {
            this.polyObj[a]._collapsed = false;
            this.polyObj[a]._idd = a;
            this.polyObj[a]._ind = this.items.length;
            this.items[this.items.length] = this.polyObj[a];
            var nod = document.createElement("DIV");
            nod.style.position = "relative";
            nod.style.left = "0px";
            nod.style.top = "0px";
            nod.style.width = this.polyObj[a].style.width;
            nod.style.height = this.polyObj[a].style.height;
            nod.style.overflow = "hidden";
            this.polyObj[a].appendChild(nod);
            var bar = document.createElement("DIV");
            bar._dockCell = a;
            bar._resize = this.polyObj[a]._resize;
            bar.className = "dhtmlxPolyInfoBar";
            bar.innerHTML = "<div class='dhtmlxInfoBarLabel'>" + a + "</div>" +
                "<div class='dhtmlxInfoBarButtonsFake'><div class='dhtmlxInfoBarButtonsFake2'></div></div>" +
                "<div class='dhtmlxInfoButtonDock' title='" + this.i18n.dock + "'></div>" +
                "<div class='dhtmlxInfoButtonUnDock' style='display: none;' title='" + this.i18n.undock + "'></div>" +
                "<div class='dhtmlxInfoButtonShowHide_" + bar._resize + "' title='" + this.i18n.collapse + "'></div>" +
                "<div class='dhtmlxLineL'></div>" +
                "<div class='dhtmlxLineR'></div>";
            if (this.polyObj[a]._initCPanel == true) {
                bar._h = this._CPanelHeight;
                bar.style.display = "";
            } else {
                bar._h = 0;
                bar.style.display = "none";
            }
            ;
            this.polyObj[a].childNodes[0].appendChild(bar);
            bar.ondblclick = function () {
                that.callEvent("onDblClick", [this._dockCell]);
            };
            bar.childNodes[4].onclick = function () {
                var pId = this.parentNode._dockCell;
                if (that._isCollapsed(pId)) {
                    that._expand(pId, "hide");
                } else {
                    that._collapse(pId, "hide");
                }
            };
            for (var r = 0; r < bar.childNodes.length; r++) {
                bar.childNodes[r].onselectstart = function (e) {
                    e = e || event;
                    e.returnValue = false;
                }
            }
            ;
            var contObj = document.createElement("DIV");
            contObj.className = "dhxcont_global_content_area";
            this.polyObj[a].childNodes[0].appendChild(contObj);
            var cont = new dhtmlXContainer(this.polyObj[a]);
            cont.setContent(contObj);
            if (this.skin == "dhx_web")this.polyObj[a]._setPadding(this.skinParams[this.skin]["cell_pading_max"], "dhxcont_layout_dhx_web");
            this.polyObj[a].adjustContent(this.polyObj[a].childNodes[0], this.skinParams[this.skin]["cpanel_height"]);
        }
        ;
        this._fixIcons();
    };
    this._resX = null;
    this._resY = null;
    this._resObj = null;
    this._resFunc = null;
    this._anyExpL = null;
    this._anyExpR = null;
    this._anyExpT = null;
    this._anyExpB = null;
    this._expand = function (pId, mode) {
        this._doExpand(this.polyObj[pId]._resize, pId, this.polyObj[pId]._rowData, mode);
    };
    this._collapse = function (pId, mode) {
        if (this._isCollapsed(pId)) return;
        this.polyObj[pId]._savedW = parseInt(this.polyObj[pId].style.width);
        this.polyObj[pId]._savedH = parseInt(this.polyObj[pId].style.height);
        this._doCollapse(this.polyObj[pId]._resize, pId, this.polyObj[pId]._rowData, mode);
    };
    this._isCollapsed = function (pId) {
        return this.polyObj[pId]._collapsed;
    };
    this._checkAlterMinSize = function (data) {
        this._alterSizes = new Array();
        for (var q = 0; q < data.length; q++) {
            for (var w = 0; w < data[q].length; w++) {
                if (this.polyObj[data[q][w]].vs[this.polyObj[data[q][w]].av].layout != null) {
                    var dims = this.polyObj[data[q][w]].vs[this.polyObj[data[q][w]].av].layout._defineWindowMinDimension(this.polyObj[data[q][w]], true);
                    dims[0] = data[q][w];
                    this._alterSizes[this._alterSizes.length] = dims;
                }
            }
        }
    };
    this._findDockCellsVer = function (resObj) {
        var res = new Array(null, null);
        if (resObj == null) {
            return res;
        }
        ;
        var anyExpL = null;
        for (var q = resObj._left.length - 1; q >= 0; q--) {
            if (anyExpL == null) {
                if (typeof(resObj._left[q]) == "object") {
                    var isBlocked = false;
                    for (var w = 0; w < resObj._left[q].length; w++) {
                        isBlocked = isBlocked || (this.polyObj[resObj._left[q][w]]._isBlockedWidth || false);
                    }
                    ;
                    if (!isBlocked) {
                        anyExpL = resObj._left[q];
                    }
                } else if (this.polyObj[resObj._left[q]]._collapsed == false) {
                    if (!this.polyObj[resObj._left[q]]._isBlockedWidth) {
                        anyExpL = resObj._left[q];
                    }
                }
            }
        }
        ;
        var anyExpR = null;
        for (var q = 0; q < resObj._right.length; q++) {
            if (anyExpR == null) {
                if (typeof(resObj._right[q]) == "object") {
                    var isBlocked = false;
                    for (var w = 0; w < resObj._right[q].length; w++) {
                        isBlocked = isBlocked || (this.polyObj[resObj._right[q][w]]._isBlockedWidth || false);
                    }
                    ;
                    if (!isBlocked) {
                        anyExpR = resObj._right[q];
                    }
                } else if (this.polyObj[resObj._right[q]]._collapsed == false) {
                    if (!this.polyObj[resObj._right[q]]._isBlockedWidth) {
                        anyExpR = resObj._right[q];
                    }
                }
            }
        }
        ;
        if (anyExpL == null || anyExpR == null) {
            return res;
        }
        ;
        if (typeof(anyExpL) == "string") {
            anyExpL = new Array(anyExpL);
        }
        ;
        if (typeof(anyExpR) == "string") {
            anyExpR = new Array(anyExpR);
        }
        ;
        res[0] = anyExpL;
        res[1] = anyExpR;
        this._checkAlterMinSize(res);
        this._minWLAlter = 0;
        this._minWRAlter = 0;
        if (this._alterSizes.length > 0 && this._effects["resize"] == true) {
            var objL = new Array();
            var objR = new Array();
            for (var q = 0; q < anyExpL.length; q++) {
                objL[q] = this.polyObj[anyExpL[q]];
            }
            ;
            for (var q = 0; q < anyExpR.length; q++) {
                objR[q] = this.polyObj[anyExpR[q]];
            }
            ;
            for (var q = 0; q < objL.length; q++) {
                for (var w = 0; w < this._alterSizes.length; w++) {
                    if (this._alterSizes[w][0] == objL[q]._idd && this._minWLAlter < this._alterSizes[w][1]) {
                        this._minWLAlter = this._alterSizes[w][1];
                    }
                }
            }
            ;
            for (var q = 0; q < objR.length; q++) {
                for (var w = 0; w < this._alterSizes.length; w++) {
                    if (this._alterSizes[w][0] == objR[q]._idd && this._maxWRAlter < this._alterSizes[w][1]) {
                        this._minWRAlter = this._alterSizes[w][1];
                    }
                }
            }
        }
        ;
        return res;
    };
    this._findDockCellsHor = function (resObj) {
        var res = new Array(null, null);
        if (resObj == null) {
            return res;
        }
        ;
        var anyExpT = null;
        for (var q = resObj._top.length - 1; q >= 0; q--) {
            if (anyExpT == null) {
                if (typeof(resObj._top[q]) == "object") {
                    var isBlocked = false;
                    for (var w = 0; w < resObj._top[q].length; w++) {
                        isBlocked = isBlocked || (this.polyObj[resObj._top[q][w]]._isBlockedHeight || false);
                    }
                    ;
                    if (!isBlocked) {
                        anyExpT = resObj._top[q];
                    }
                } else if (this.polyObj[resObj._top[q]]._collapsed == false) {
                    if (!this.polyObj[resObj._top[q]]._isBlockedHeight) {
                        anyExpT = resObj._top[q];
                    }
                }
            }
        }
        ;
        var anyExpB = null;
        for (var q = 0; q < resObj._bottom.length; q++) {
            if (anyExpB == null) {
                if (typeof(resObj._bottom[q]) == "object") {
                    var isBlocked = false;
                    for (var w = 0; w < resObj._bottom[q].length; w++) {
                        isBlocked = isBlocked || (this.polyObj[resObj._bottom[q][w]]._isBlockedHeight || false);
                    }
                    ;
                    if (!isBlocked) {
                        anyExpB = resObj._bottom[q];
                    }
                } else if (this.polyObj[resObj._bottom[q]]._collapsed == false) {
                    if (!this.polyObj[resObj._bottom[q]]._isBlockedHeight) {
                        anyExpB = resObj._bottom[q];
                    }
                }
            }
        }
        ;
        if (anyExpT == null || anyExpB == null) {
            return res;
        }
        ;
        if (typeof(anyExpT) == "string") {
            anyExpT = new Array(anyExpT);
        }
        ;
        if (typeof(anyExpB) == "string") {
            anyExpB = new Array(anyExpB);
        }
        ;
        res[0] = anyExpT;
        res[1] = anyExpB;
        this._checkAlterMinSize(res);
        this._minHTAlter = 0;
        this._minHBAlter = 0;
        if (this._alterSizes.length > 0 && this._effects["resize"] == true) {
            var objT = new Array();
            var objB = new Array();
            for (var q = 0; q < anyExpT.length; q++) {
                objT[q] = this.polyObj[anyExpT[q]];
            }
            ;
            for (var q = 0; q < anyExpB.length; q++) {
                objB[q] = this.polyObj[anyExpB[q]];
            }
            ;
            for (var q = 0; q < objT.length; q++) {
                for (var w = 0; w < this._alterSizes.length; w++) {
                    if (this._alterSizes[w][0] == objT[q]._idd && this._minHTAlter < this._alterSizes[w][2]) {
                        this._minHTAlter = this._alterSizes[w][2];
                    }
                }
            }
            ;
            for (var q = 0; q < objB.length; q++) {
                for (var w = 0; w < this._alterSizes.length; w++) {
                    if (this._alterSizes[w][0] == objB[q]._idd && this._minHBAlter < this._alterSizes[w][2]) {
                        this._minHBAlter = this._alterSizes[w][2];
                    }
                }
            }
        }
        ;
        return res;
    };
    this._resizeVer = function (e) {
        if (this._resObj == null || this._anyExpL == null || this._anyExpR == null)return;
        if (this._effects["resize"] == false) {
            this._resX = e.clientX;
            var offsetX = e.clientX - this._resXStart;
            if (-offsetX > this._resXMaxWidthLeft && offsetX < 0) {
                offsetX = -this._resXMaxWidthLeft;
                this._resX = offsetX + this._resXStart;
            }
            ;
            if (offsetX > this._resXMaxWidthRight && offsetX > 0) {
                offsetX = this._resXMaxWidthRight;
                this._resX = offsetX + this._resXStart;
            }
            ;
            this.sizer.style.left = this.sizer._leftXStart + offsetX + "px";
            return;
        }
        ;
        var anyExpL = this._anyExpL;
        var anyExpR = this._anyExpR;
        var newX = e.clientX;
        var offsetX = e.clientX - that._resX;
        var objL = new Array();
        var objR = new Array();
        for (var q = 0; q < anyExpL.length; q++) {
            objL[q] = this.polyObj[anyExpL[q]];
        }
        ;
        for (var q = 0; q < anyExpR.length; q++) {
            objR[q] = this.polyObj[anyExpR[q]];
        }
        ;
        var wL = parseInt(objL[0].style.width);
        var wR = parseInt(objR[0].style.width);
        if (offsetX < 0) {
            var newWL = wL + offsetX;
            if (newWL > objL[0]._minW && newWL > this._minWLAlter) {
                var newWR = wR + wL - newWL;
                for (var q = 0; q < objL.length; q++)this._setW(objL[q], newWL);
                for (var q = 0; q < objR.length; q++)this._setW(objR[q], newWR);
                this._resX = newX;
            }
        } else if (offsetX > 0) {
            var newWR = wR - offsetX;
            if (newWR > objR[0]._minW && newWR > this._minWRAlter) {
                var newWL = wL + wR - newWR;
                for (var q = 0; q < objL.length; q++)this._setW(objL[q], newWL);
                for (var q = 0; q < objR.length; q++)this._setW(objR[q], newWR);
                this._resX = newX;
            }
        }
    };
    this._resizeHor = function (e) {
        if (this._resObj == null || this._anyExpT == null || this._anyExpB == null)return;
        if (this._effects["resize"] == false) {
            this._resY = e.clientY;
            var offsetY = e.clientY - this._resYStart;
            if (-offsetY > this._resYMaxHeightTop && offsetY < 0) {
                offsetY = -this._resYMaxHeightTop;
                this._resY = offsetY + this._resYStart;
            }
            ;
            if (offsetY > this._resYMaxHeightBottom && offsetY > 0) {
                offsetY = this._resYMaxHeightBottom;
                this._resY = offsetY + this._resYStart;
            }
            ;
            this.sizer.style.top = this.sizer._topYStart + offsetY + "px";
            return;
        }
        ;
        var anyExpT = this._anyExpT;
        var anyExpB = this._anyExpB;
        var newY = e.clientY;
        var offsetY = e.clientY - that._resY;
        var objT = new Array();
        var objB = new Array();
        for (var q = 0; q < anyExpT.length; q++) {
            objT[q] = this.polyObj[anyExpT[q]];
        }
        ;
        for (var q = 0; q < anyExpB.length; q++) {
            objB[q] = this.polyObj[anyExpB[q]];
        }
        ;
        var hT = parseInt(objT[0].style.height);
        var hB = parseInt(objB[0].style.height);
        if (offsetY < 0) {
            var newHT = hT + offsetY;
            if (newHT > objT[0]._minH + this._minHTAlter) {
                var newHB = hB + hT - newHT;
                for (var q = 0; q < objT.length; q++)this._setH(objT[q], newHT);
                for (var q = 0; q < objB.length; q++)this._setH(objB[q], newHB);
                this._resY = newY;
            }
        } else if (offsetY > 0) {
            var newHB = hB - offsetY;
            if (newHB > objB[0]._minH + this._minHBAlter) {
                var newHT = hT + hB - newHB;
                for (var q = 0; q < objT.length; q++)this._setH(objT[q], newHT);
                for (var q = 0; q < objB.length; q++)this._setH(objB[q], newHB);
                this._resY = newY;
            }
        }
    };
    this._resizeStop = function () {
        var p = document.body.className;
        if (p.search("dhxCursorWResize") !== -1 || p.search("dhxCursorNResize") !== -1) {
            document.body.className = String(document.body.className).replace(/dhxCursorWResize/g, "").replace(/dhxCursorNResize/g, "");
        }
        ;
        if (this._resObj == null)return;
        if (this._effects["resize"] == false) {
            this.sizer.style.display = "none";
            if (this._resObj._dir == "hor") {
                var objTop = (typeof(this._anyExpT[0]) == "object" ? this._anyExpT[0][0] : this._anyExpT[0]);
                var offsetY = this._resY - this._resYStart;
                var newH = parseInt(this.polyObj[objTop].style.height) + offsetY;
                this._setHeight(objTop, newH);
            } else {
                var objLeft = (typeof(this._anyExpL[0]) == "object" ? this._anyExpL[0][0] : this._anyExpL[0]);
                var offsetX = this._resX - this._resXStart;
                var newW = parseInt(this.polyObj[objLeft].style.width) + offsetX;
                this._setWidth(objLeft, newW);
            }
            ;
            var objs = {};
            var parseData = function (data) {
                for (var a in data) {
                    if (typeof(data[a]) == "object") {
                        parseData(data[a]);
                    }
                    ;
                    objs[data[a]] = true;
                }
            };
            parseData(this._anyExpT);
            parseData(this._anyExpB);
            parseData(this._anyExpL);
            parseData(this._anyExpR);
            var ids = new Array();
            for (var a in objs) {
                ids[ids.length] = a;
            }
            ;
            if (typeof(this._anyExpT) == "object" && this._anyExpT != null) {
                this.updateNestedObjectsArray(this._anyExpT);
                this._anyExpT = null;
            }
            ;
            if (typeof(this._anyExpB) == "object" && this._anyExpB != null) {
                this.updateNestedObjectsArray(this._anyExpB);
                this._anyExpB = null;
            }
            ;
            if (typeof(this._anyExpL) == "object" && this._anyExpL != null) {
                this.updateNestedObjectsArray(this._anyExpL);
                this._anyExpL = null;
            }
            ;
            if (typeof(this._anyExpR) == "object" && this._anyExpR != null) {
                this.updateNestedObjectsArray(this._anyExpR);
                this._anyExpR = null;
            }
            ;
            this._resObj = null;
            this._resFunc = null;
            this._hideCovers();
            this.callEvent("onPanelResizeFinish", [ids]);
            return;
        }
        ;
        var poly = new Array();
        if (this._resObj._left != null) {
            for (var q = 0; q < this._resObj._left.length; q++) {
                poly[poly.length] = this._resObj._left[q];
            }
        }
        ;
        if (this._resObj._right != null) {
            for (var q = 0; q < this._resObj._right.length; q++) {
                poly[poly.length] = this._resObj._right[q];
            }
        }
        ;
        if (this._resObj._top != null) {
            for (var q = 0; q < this._resObj._top.length; q++) {
                poly[poly.length] = this._resObj._top[q];
            }
        }
        ;
        if (this._resObj._bottom != null) {
            for (var q = 0; q < this._resObj._bottom.length; q++) {
                poly[poly.length] = this._resObj._bottom[q];
            }
        }
        ;
        this._resFunc = null;
        this._resObj = null;
        this._hideCovers();
        var cells = new Array();
        for (var q = 0; q < poly.length; q++) {
            if (typeof(poly[q]) == "object") {
                for (var w = 0; w < poly[q].length; w++) {
                    cells[cells.length] = this.polyObj[poly[q][w]];
                }
            } else {
                cells[cells.length] = this.polyObj[poly[q]];
            }
        }
        ;
        for (var q = 0; q < cells.length; q++)cells[q].updateNestedObjects();
        this.callEvent("onPanelResizeFinish", []);
    };
    this._showCovers = function () {
        for (var a in this.polyObj) {
            if (this._effects["highlight"] && this._isResizable(a)) {
                this.polyObj[a].showCoverBlocker();
            }
        }
    };
    this._hideCovers = function () {
        for (var a in this.polyObj) {
            this.polyObj[a].hideCoverBlocker();
        }
    };
    this._isResizable = function (pId) {
        var need = false;
        for (var q = 0; q < this._resAreaData.length; q++) {
            need = need || (this._resAreaData[q] == pId);
        }
        ;
        return need;
    };
    this._collectResAreaData = function (obj) {
        for (var q = 0; q < obj.length; q++) {
            if (typeof(obj[q]) == "string") {
                this._resAreaData[this._resAreaData.length] = obj[q];
            } else if (typeof(obj[q]) == "object") {
                this._collectResAreaData(obj[q]);
            }
        }
    };
    this._doOnDoubleClick = function (sep) {
        if (sep._dblClick == null)return;
        if (this.polyObj[sep._dblClick] == null)return;
        if (this.polyObj[sep._dblClick]._noHeader)return;
        var obj = this.polyObj[sep._dblClick];
        if (obj.childNodes[0].style.display == "none")return;
        if (obj._collapsed == true) {
            this._doExpand(obj._resize, sep._dblClick, obj._rowData, "hide");
        } else {
            obj._savedW = parseInt(obj.style.width);
            obj._savedH = parseInt(obj.style.height);
            this._doCollapse(obj._resize, sep._dblClick, obj._rowData, "hide");
        }
        ;
        return true;
    };
    this._doOnSelectStart = function (e) {
        e = e || event;
        if (that._resObj != null)e.returnValue = false;
    };
    this._doOnMouseMove = function (e) {
        e = e || event;
        if (that._resObj != null && that._resFunc != null)that._resFunc(e);
    };
    this._doOnMouseUp = function () {
        that._resizeStop();
    };
    if (_isIE) {
        document.body.attachEvent("onselectstart", that._doOnSelectStart);
        document.body.attachEvent("onmousemove", that._doOnMouseMove);
        document.body.attachEvent("onmouseup", that._doOnMouseUp);
    } else {
        document.body.addEventListener("mousemove", that._doOnMouseMove, false);
        document.body.addEventListener("mouseup", that._doOnMouseUp, false);
    }
    ;
    this._doExpand = function (dir, pId, rowData, mode) {
        if (rowData.length <= 1)return;
        var ind = -1;
        for (var q = 0; q < rowData.length; q++) {
            if (rowData[q] == pId) {
                ind = q;
            }
        }
        ;
        if (ind == -1)return;
        var anyExp = null;
        for (var q = ind + 1; q < rowData.length; q++) {
            if (anyExp == null) {
                if (typeof(rowData[q]) == "string") {
                    if (this.polyObj[rowData[q]]._collapsed == false) {
                        anyExp = rowData[q];
                    }
                } else {
                    anyExp = rowData[q];
                }
            }
        }
        ;
        if (anyExp == null) {
            for (var q = ind - 1; q >= 0; q--) {
                if (anyExp == null) {
                    if (typeof(rowData[q]) == "string") {
                        if (this.polyObj[rowData[q]]._collapsed == false) {
                            anyExp = rowData[q];
                        }
                    } else {
                        anyExp = rowData[q];
                    }
                }
            }
        }
        ;
        if (anyExp == null)return;
        if (typeof(anyExp) != "object") {
            anyExp = new Array(anyExp);
        }
        ;
        if (dir == "hor") {
            var availSpace = 65536;
            for (var q = 0; q < anyExp.length; q++) {
                var newDim = (this.polyObj[anyExp[q]].vs[this.polyObj[anyExp[q]].av].layout != null ? this.polyObj[anyExp[q]].vs[this.polyObj[anyExp[q]].av].layout._defineWindowMinDimension(this.polyObj[anyExp[q]], true) : [0, 0]);
                var av2 = parseInt(this.polyObj[anyExp[q]].style.width) - this._minWidth - newDim[1];
                if (av2 < availSpace)availSpace = av2;
            }
            ;
            var maxSize = this.polyObj[pId]._savedW;
            if (maxSize > availSpace)maxSize = availSpace;
            if (maxSize < this._minWidth)return;
            var step = Math.round(maxSize / 3);
        } else {
            var availSpace = 65536;
            for (var q = 0; q < anyExp.length; q++) {
                var newDim = (this.polyObj[anyExp[q]].vs[this.polyObj[anyExp[q]].av].layout != null ? this.polyObj[anyExp[q]].vs[this.polyObj[anyExp[q]].av].layout._defineWindowMinDimension(this.polyObj[anyExp[q]], true) : [0, 0, 0]);
                var av2 = parseInt(this.polyObj[anyExp[q]].style.height) - this._minHeight - newDim[2];
                if (av2 < availSpace)availSpace = av2;
            }
            ;
            var maxSize = this.polyObj[pId]._savedH;
            if (maxSize > availSpace)maxSize = availSpace;
            if (maxSize < this._minHeight)return;
            var step = Math.round(maxSize / 3);
        }
        ;
        this.polyObj[pId].childNodes[0].childNodes[1].style.display = "";
        this.polyObj[pId].childNodes[0].childNodes[0].className = "dhtmlxPolyInfoBar";
        this.polyObj[pId].childNodes[0].childNodes[0].childNodes[1].style.display = "";
        this.polyObj[pId].childNodes[0].childNodes[0].childNodes[2].style.display = "";
        this.polyObj[pId].childNodes[0].childNodes[0].childNodes[4].style.display = "";
        var obj2 = new Array();
        for (var q = 0; q < anyExp.length; q++) {
            obj2[q] = this.polyObj[anyExp[q]];
        }
        ;
        if (this.polyObj[pId].className == "dhtmlxLayoutSinglePolyTabbarCollapsed") {
            this.polyObj[pId].className = "dhtmlxLayoutSinglePolyTabbar";
        }
        ;
        this._expandEffect(this.polyObj[pId], obj2, maxSize, mode, (this._effects["collapse"] == true ? step : 1000000), dir);
    };
    this._doCollapse = function (dir, pId, rowData, mode) {
        if (rowData.length <= 1)return;
        var ind = -1;
        for (var q = 0; q < rowData.length; q++) {
            if (rowData[q] == pId) {
                ind = q;
            }
        }
        ;
        if (ind == -1)return;
        var anyExp = null;
        for (var q = ind + 1; q < rowData.length; q++) {
            if (anyExp == null) {
                if (typeof(rowData[q]) == "string") {
                    if (this.polyObj[rowData[q]]._collapsed == false) {
                        anyExp = rowData[q];
                    }
                } else {
                    anyExp = rowData[q];
                }
            }
        }
        ;
        if (anyExp == null) {
            for (var q = ind - 1; q >= 0; q--) {
                if (anyExp == null) {
                    if (typeof(rowData[q]) == "string") {
                        if (this.polyObj[rowData[q]]._collapsed == false) {
                            anyExp = rowData[q];
                        }
                    } else {
                        anyExp = rowData[q];
                    }
                }
            }
        }
        ;
        if (anyExp == null) {
            if (rowData[ind + 1] != null) {
                anyExp = rowData[ind + 1];
            }
        }
        ;
        if (anyExp == null) {
            if (ind - 1 >= 0) {
                if (rowData[ind - 1] != null) {
                    anyExp = rowData[ind - 1];
                }
            }
        }
        ;
        if (anyExp != null) {
            if (typeof(anyExp) != "object") {
                if (this.polyObj[anyExp]._collapsed == true) {
                    this.polyObj[anyExp].childNodes[0].childNodes[1].style.display = "";
                    this.polyObj[anyExp]._collapsed = false;
                    this.polyObj[anyExp].childNodes[0].childNodes[0].className = "dhtmlxPolyInfoBar";
                    this.polyObj[anyExp].childNodes[0].childNodes[0].childNodes[1].style.display = "";
                    this.polyObj[anyExp].childNodes[0].childNodes[0].childNodes[4].title = this.i18n.collapse;
                    this.polyObj[anyExp].childNodes[0].childNodes[0].childNodes[2].style.display = "";
                    this.polyObj[anyExp].childNodes[0].childNodes[0].childNodes[3].style.display = "none";
                    this.polyObj[anyExp].childNodes[0].childNodes[0].childNodes[4].style.display = "";
                    if (this.polyObj[anyExp]._isUnDocked === true) {
                        this.dockWindow(anyExp);
                    }
                    ;
                    if (this.polyObj[anyExp].className == "dhtmlxLayoutSinglePolyTabbarCollapsed") {
                        this.polyObj[anyExp].className = "dhtmlxLayoutSinglePolyTabbar";
                    }
                    ;
                    this._fixSplitters();
                    this._fixIcons();
                    this.polyObj[anyExp].title = null;
                    this.callEvent("onExpand", [anyExp]);
                }
                ;
                anyExp = new Array(anyExp);
            }
            ;
            var obj2 = new Array();
            for (var q = 0; q < anyExp.length; q++) {
                obj2[q] = this.polyObj[anyExp[q]];
            }
            ;
            if (dir == "hor") {
                var step = Math.round(Math.max(this.polyObj[pId].offsetWidth, this.polyObj[anyExp[0]].offsetWidth) / 3);
            } else {
                var step = Math.round(Math.max(this.polyObj[pId].offsetHeight, this.polyObj[anyExp[0]].offsetHeight) / 3);
            }
            ;
            this.polyObj[pId].childNodes[0].childNodes[1].style.display = "none";
            this._collapseEffect(this.polyObj[pId], obj2, mode, (this._effects["collapse"] == true ? step : 1000000), dir);
        }
    };
    this.setEffect = function (efName, efValue) {
        if (this._effects[efName] != null && typeof(efValue) == "boolean") {
            this._effects[efName] = efValue;
        }
    };
    this.getEffect = function (efName) {
        if (this._effects[efName] != null) {
            return this._effects[efName];
        }
        ;
        return null;
    };
    this._expandEffect = function (obj, obj2, maxSize, mode, step, dir) {
        if (dir == "hor") {
            var s = parseInt(obj.style.width);
            var s2 = parseInt(obj2[0].style.width);
        } else {
            var s = parseInt(obj.style.height);
            var s2 = parseInt(obj2[0].style.height);
        }
        ;
        var newS = s + step;
        if (newS > maxSize) {
            newS = maxSize;
        }
        ;
        if (dir == "hor") {
            obj.style.width = newS + "px";
            obj.childNodes[0].style.width = obj.style.width;
        } else {
            obj.style.height = newS + "px";
            obj.childNodes[0].style.height = obj.style.height;
        }
        ;
        obj.adjustContent(obj.childNodes[0], (obj._noHeader ? 0 : this.skinParams[this.skin]["cpanel_height"]));
        for (var q = 0; q < obj2.length; q++) {
            if (dir == "hor") {
                obj2[q].style.width = s2 + s - newS + "px";
                obj2[q].childNodes[0].style.width = obj2[q].style.width;
            } else {
                obj2[q].style.height = s2 + s - newS + "px";
                obj2[q].childNodes[0].style.height = obj2[q].style.height;
            }
            ;
            obj2[q].adjustContent(obj2[q].childNodes[0], (obj2[q]._noHeader ? 0 : this.skinParams[this.skin]["cpanel_height"]));
        }
        ;
        if (newS != maxSize) {
            window.setTimeout(function () {
                that._expandEffect(obj, obj2, maxSize, mode, step, dir);
            }, 4);
        } else {
            obj._collapsed = false;
            for (var q = 0; q < obj2.length; q++) {
                obj2[q].updateNestedObjects();
            }
            ;
            this.polyObj[obj._idd].updateNestedObjects();
            this.polyObj[obj._idd].childNodes[0].childNodes[0].childNodes[4].title = this.i18n.collapse;
            this._fixSplitters();
            this._fixIcons();
            obj.title = null;
            this.callEvent("onExpand", [obj._idd]);
        }
    };
    this._collapseEffect = function (obj, obj2, mode, step, dir) {
        if (dir == "hor") {
            var s = parseInt(obj.style.width);
            var s2 = parseInt(obj2[0].style.width);
        } else {
            var s = parseInt(obj.style.height);
            var s2 = parseInt(obj2[0].style.height);
        }
        ;
        var newS = s - step;
        if (dir == "hor") {
            if (newS < this._collapsedW) {
                newS = this._collapsedW;
            }
            ;
            obj.style.width = newS + "px";
            obj.childNodes[0].style.width = obj.style.width;
        } else {
            if (newS < this._collapsedH) {
                newS = this._collapsedH;
            }
            ;
            obj.style.height = newS + "px";
            obj.childNodes[0].style.height = obj.style.height;
        }
        ;
        for (var q = 0; q < obj2.length; q++) {
            if (dir == "hor") {
                obj2[q].style.width = s2 + (s - newS) + "px";
                obj2[q].childNodes[0].style.width = obj2[q].style.width;
            } else {
                obj2[q].style.height = s2 + (s - newS) + "px";
                obj2[q].childNodes[0].style.height = obj2[q].style.height;
            }
            ;
            obj2[q].adjustContent(obj2[q].childNodes[0], (obj2[q]._noHeader ? 0 : this.skinParams[this.skin]["cpanel_height"]));
        }
        ;
        if ((newS > this._collapsedW && dir == "hor") || (newS > this._collapsedH && dir == "ver")) {
            window.setTimeout(function () {
                that._collapseEffect(obj, obj2, mode, step, dir);
            }, 4);
        } else {
            for (var q = 0; q < obj2.length; q++) {
                if (dir == "hor") {
                    obj2[q].style.width = s2 + (s - newS) + "px";
                    obj2[q].childNodes[0].style.width = obj2[q].style.width;
                } else {
                    obj2[q].style.height = s2 + (s - newS) + "px";
                    obj2[q].childNodes[0].style.height = obj2[q].style.height;
                }
                ;
                obj2[q].adjustContent(obj2[q].childNodes[0], (obj2[q]._noHeader ? 0 : this.skinParams[this.skin]["cpanel_height"]));
            }
            ;
            obj._collapsed = true;
            if (dir == "hor") {
                obj.childNodes[0].childNodes[0].className = "dhtmlxPolyInfoBarCollapsedVer";
            } else {
                obj.childNodes[0].childNodes[0].className = "dhtmlxPolyInfoBarCollapsedHor";
            }
            ;
            for (var q = 0; q < obj2.length; q++) {
                obj2[q].updateNestedObjects();
            }
            ;
            if (mode == "hide") {
                obj.childNodes[0].childNodes[0].childNodes[1].style.display = "";
                obj.childNodes[0].childNodes[0].childNodes[2].style.display = "none";
                obj.childNodes[0].childNodes[0].childNodes[3].style.display = "none";
                obj.childNodes[0].childNodes[0].childNodes[4].style.display = "";
            } else {
                obj.childNodes[0].childNodes[0].childNodes[1].style.display = "";
                obj.childNodes[0].childNodes[0].childNodes[2].style.display = "";
                obj.childNodes[0].childNodes[0].childNodes[3].style.display = "none";
                obj.childNodes[0].childNodes[0].childNodes[4].style.display = "none";
            }
            ;
            if (obj.className == "dhtmlxLayoutSinglePolyTabbar") {
                obj.className = "dhtmlxLayoutSinglePolyTabbarCollapsed";
            }
            ;
            this.polyObj[obj._idd].childNodes[0].childNodes[0].childNodes[4].title = this.i18n.expand;
            this._fixSplitters();
            this._fixIcons();
            obj.title = obj.getText();
            this.callEvent("onCollapse", [obj._idd]);
        }
    };
    this._setW = function (cellObj, w) {
        cellObj.style.width = w + "px";
        cellObj.childNodes[0].style.width = cellObj.style.width;
        cellObj.adjustContent(cellObj.childNodes[0], (cellObj._noHeader ? 0 : this.skinParams[this.skin]["cpanel_height"]));
    };
    this._setH = function (cellObj, h) {
        cellObj.style.height = h + "px";
        cellObj.childNodes[0].style.height = cellObj.style.height;
        cellObj.adjustContent(cellObj.childNodes[0], (cellObj._noHeader ? 0 : this.skinParams[this.skin]["cpanel_height"]));
    };
    this._setWidth = function (pId, width) {
        if (this.polyObj[pId] == null)return;
        if (!Number(width)) return;
        var sep = null;
        for (var q = 0; q < this.sepVer.length; q++) {
            var p = this.sepVer[q]._left;
            if (p[p.length - 1] == pId) {
                sep = new Array(this.sepVer[q], "left");
            } else if (typeof(p[p.length - 1]) == "object") {
                var k = p[p.length - 1];
                for (var e = 0; e < k.length; e++) {
                    if (k[e] == pId) {
                        sep = new Array(this.sepVer[q], "left");
                    }
                }
            }
            ;
            var p = this.sepVer[q]._right;
            if (p[0] == pId) {
                sep = new Array(this.sepVer[q], "right");
            } else if (typeof(p[0]) == "object") {
                var k = p[0];
                for (var e = 0; e < k.length; e++) {
                    if (k[e] == pId) {
                        sep = new Array(this.sepVer[q], "right");
                    }
                }
            }
        }
        ;
        if (sep != null) {
            var set = this._findDockCellsVer(sep[0]);
            var anyExpL = set[0];
            var anyExpR = set[1];
            if (anyExpL == null || anyExpR == null)return;
            var sumSize = parseInt(this.polyObj[anyExpL[0]].style.width) + parseInt(this.polyObj[anyExpR[0]].style.width);
            if (width < this._minWidth) {
                width = this._minWidth;
            } else if (width > sumSize - this._minWidth) {
                width = sumSize - this._minWidth;
            }
            ;
            var width2 = sumSize - width;
            for (var q = 0; q < anyExpL.length; q++) {
                this._setW(this.polyObj[anyExpL[q]], (sep[1] == "left" ? width : width2));
                this.polyObj[anyExpL[q]].updateNestedObjects();
            }
            ;
            for (var q = 0; q < anyExpR.length; q++) {
                this._setW(this.polyObj[anyExpR[q]], (sep[1] == "right" ? width : width2));
                this.polyObj[anyExpR[q]].updateNestedObjects();
            }
        }
    };
    this._setHeight = function (pId, height) {
        if (this.polyObj[pId] == null)return;
        if (!Number(height)) return;
        var sep = null;
        for (var q = 0; q < this.sepHor.length; q++) {
            var p = this.sepHor[q]._top;
            if (p[p.length - 1] == pId) {
                sep = new Array(this.sepHor[q], "top");
            } else if (typeof(p[p.length - 1]) == "object") {
                var k = p[p.length - 1];
                for (var e = 0; e < k.length; e++) {
                    if (k[e] == pId) {
                        sep = new Array(this.sepHor[q], "top");
                    }
                }
            }
            ;
            var p = this.sepHor[q]._bottom;
            if (p[0] == pId) {
                sep = new Array(this.sepHor[q], "bottom");
            } else if (typeof(p[0]) == "object") {
                var k = p[0];
                for (var e = 0; e < k.length; e++) {
                    if (k[e] == pId) {
                        sep = new Array(this.sepHor[q], "bottom");
                    }
                }
            }
        }
        ;
        if (sep != null) {
            var set = this._findDockCellsHor(sep[0]);
            var anyExpT = set[0];
            var anyExpB = set[1];
            if (anyExpT == null || anyExpB == null)return;
            var sumSize = parseInt(this.polyObj[anyExpT[0]].style.height) + parseInt(this.polyObj[anyExpB[0]].style.height);
            if (height < this._minHeight) {
                height = this._minHeight;
            } else if (height > sumSize - this._minHeight) {
                height = sumSize - this._minHeight;
            }
            ;
            var height2 = sumSize - height;
            for (var q = 0; q < anyExpT.length; q++) {
                this._setH(this.polyObj[anyExpT[q]], (sep[1] == "top" ? height : height2));
                this.polyObj[anyExpT[q]].updateNestedObjects();
            }
            ;
            for (var q = 0; q < anyExpB.length; q++) {
                this._setH(this.polyObj[anyExpB[q]], (sep[1] == "bottom" ? height : height2));
                this.polyObj[anyExpB[q]].updateNestedObjects();
            }
        }
    };
    this.updateNestedObjectsArray = function (obj) {
        for (var q = 0; q < obj.length; q++) {
            if (typeof(obj[q]) == "object") {
                this.updateNestedObjectsArray(obj[q]);
            } else {
                this.polyObj[obj[q]].updateNestedObjects();
            }
        }
    };
    this.dockWindow = function (id) {
        if (!this.dhxWins)return;
        if (!this.dhxWins.window(this.dhxWinsIdPrefix + id)) return;
        this.dhxWins.window(this.dhxWinsIdPrefix + id).close();
        this.dhxWins.window(this.dhxWinsIdPrefix + id).moveContentTo(this.polyObj[id]);
        this.polyObj[id]._isUnDocked = false;
        this.callEvent("onDock", [id]);
    };
    this.unDockWindow = function (id) {
        this._initWindows(id);
        this.polyObj[id].moveContentTo(this.dhxWins.window(this.dhxWinsIdPrefix + id));
        this.polyObj[id]._isUnDocked = true;
        this.callEvent("onUnDock", [id]);
    };
    this._initWindows = function (id) {
        if (!window.dhtmlXWindows)return;
        if (!this.dhxWins) {
            this.dhxWins = new dhtmlXWindows();
            this.dhxWins.setSkin(this.skin);
            this.dhxWins.setImagePath(this.imagePath);
            this.dhxWinsIdPrefix = "";
            if (!id)return;
        }
        ;
        var idd = this.dhxWinsIdPrefix + id;
        if (!this.dhxWins.window(idd)) {
            var self = this;
            var w1 = this.dhxWins.createWindow(idd, 20, 20, 320, 200);
            w1.setText(this.polyObj[id].getText());
            w1.button("close").hide();
            w1.attachEvent("onClose", function (win) {
                win.hide();
            });
            w1.addUserButton("dock", 99, this.dhxWins.i18n.dock, "dock");
            w1.button("dock").attachEvent("onClick", function (win) {
                self.polyObj[id].dock();
            });
            w1.dockedCell = this.polyObj[id];
        } else {
            this.dhxWins.window(idd).show();
        }
    };
    this.isPanelVisible = function (pId) {
        return (!this.polyObj[pId]._noHeader);
    };
    this.showPanel = function (pId) {
        if (this.polyObj[pId] == null)return;
        if (this.polyObj[pId]._collapsed == true)return;
        var bar = this.polyObj[pId].childNodes[0].childNodes[0];
        bar.style.display = "";
        this.polyObj[pId]._noHeader = false;
        if (this.skin == "dhx_web")this.polyObj[pId]._setPadding(this.skinParams[this.skin]["cell_pading_max"], "dhxcont_layout_dhx_web");
        this.polyObj[pId].adjustContent(this.polyObj[pId].childNodes[0], this.skinParams[this.skin]["cpanel_height"]);
        this.polyObj[pId].updateNestedObjects();
    };
    this.hidePanel = function (pId) {
        if (this.polyObj[pId] == null)return;
        if (this.polyObj[pId]._collapsed == true)return;
        var bar = this.polyObj[pId].childNodes[0].childNodes[0];
        bar.style.display = "none";
        this.polyObj[pId]._noHeader = true;
        if (this.skin == "dhx_web")this.polyObj[pId]._setPadding(this.skinParams[this.skin]["cell_pading_min"], "");
        this.polyObj[pId].adjustContent(this.polyObj[pId].childNodes[0], 0);
        this.polyObj[pId].updateNestedObjects();
    };
    this.setText = function (pId, text) {
        this._changeCPanelText(pId, text);
    };
    this.getText = function (pId) {
        return this.polyObj[pId].childNodes[0].childNodes[0].childNodes[0].innerHTML;
    };
    this._changeCPanelText = function (pId, text) {
        var layout = that;
        if (layout.polyObj[pId] == null)return;
        layout.polyObj[pId].childNodes[0].childNodes[0].childNodes[0].innerHTML = text;
        if (that.dhxWins != null) {
            if (that.dhxWins.window(that.dhxWinsIdPrefix + pId) != null) {
                that.dhxWins.window(that.dhxWinsIdPrefix + pId).setText(text);
            }
        }
    };
    this.forEachItem = function (handler) {
        for (var q = 0; q < this.items.length; q++) {
            handler(this.items[q]);
        }
    };
    this._fixPositionInWin = function (w, h) {
        this.base.style.width = w + "px";
        this.base.style.height = h + "px";
    };
    this.attachMenu = function () {
        if (this.base._isWindow) {
            this.menu = this.base._window.attachMenu();
        } else {
            this.cont.obj.skin = this.skin;
            this.menu = this.cont.obj.attachMenu();
            this.cont.obj.adjustContent(this.cont.obj, 0);
            this.setSizes();
        }
        ;
        return this.menu;
    };
    this.detachMenu = function () {
        if (!this.menu)return;
        this.cont.obj.detachMenu();
        this.setSizes();
        this.menu = null;
    };
    this.showMenu = function () {
        if (!this.menu)return;
        this.cont.obj.showMenu();
        this.setSizes();
    };
    this.hideMenu = function () {
        if (!this.menu)return;
        this.cont.obj.hideMenu();
        this.setSizes();
    };
    this.attachToolbar = function () {
        if (this.base._isWindow) {
            this.toolbar = this.base._window.attachToolbar();
        } else {
            this.cont.obj.skin = this.skin;
            this.toolbar = this.cont.obj.attachToolbar();
            this.cont.obj.adjustContent(this.cont.obj, 0);
            this.setSizes();
        }
        ;
        return this.toolbar;
    };
    this.detachToolbar = function () {
        if (!this.toolbar)return;
        this.cont.obj.detachToolbar();
        this.setSizes();
        this.toolbar = null;
    };
    this.showToolbar = function () {
        if (!this.toolbar)return;
        this.cont.obj.showToolbar();
        this.setSizes();
    };
    this.hideToolbar = function () {
        if (!this.toolbar)return;
        this.cont.obj.hideToolbar();
        this.setSizes();
    };
    this.attachStatusBar = function () {
        if (this.base._isWindow) {
            this.statusbar = this.base._window.attachStatusBar();
        } else {
            this.statusbar = this.cont.obj.attachStatusBar();
            this.cont.obj.adjustContent(this.cont.obj, 0);
            this.setSizes();
        }
        ;
        return this.statusbar;
    };
    this.detachStatusBar = function () {
        if (!this.sb)return;
        this.cont.obj.detachStatusBar();
        this.setSizes();
        this.sb = null;
    };
    this.showStatusBar = function () {
        if (!this.sb)return;
        this.cont.obj.showStatusBar();
        this.setSizes();
    };
    this.hideStatusBar = function () {
        if (!this.sb)return;
        this.cont.obj.hideStatusBar();
        this.setSizes();
    };
    this.progressOn = function () {
        this._progressControlGlobal(true);
    };
    this.progressOff = function () {
        this._progressControlGlobal(false);
    };
    this._progressControl = function (id, state) {
        if (this.polyObj[id] == null)return;
        if (this.polyObj[id]._progressCover == null) {
            var p1 = document.createElement("DIV");
            p1.className = "dhtmlxLayoutPolyProgress";
            this.polyObj[id].childNodes[0].appendChild(p1);
            var p2 = document.createElement("DIV");
            p2.className = "dhtmlxLayoutPolyProgressBGIMG";
            this.polyObj[id].childNodes[0].appendChild(p2);
            this.polyObj[id]._progressCover = new Array(p1, p2);
        }
        ;
        this.polyObj[id]._progressCover[0].style.display = (state == true ? "" : "none");
        this.polyObj[id]._progressCover[1].style.display = this.polyObj[id]._progressCover[0].style.display;
    };
    this._progressControlGlobal = function (state) {
        if (this._progressCover == null) {
            var p1 = document.createElement("DIV");
            p1.className = "dhtmlxLayoutPolyProgressGlobal_" + this.skin;
            this.obj.appendChild(p1);
            var p2 = document.createElement("DIV");
            p2.className = "dhtmlxLayoutPolyProgressBGIMGGlobal_" + this.skin;
            this.obj.appendChild(p2);
            this._progressCover = new Array(p1, p2);
        }
        ;
        this._progressCover[0].style.display = (state == true ? "" : "none");
        this._progressCover[1].style.display = this._progressCover[0].style.display;
    };
    this._fixSize = function (pId, width, height) {
        if (this.polyObj[pId] == null)return;
        this.polyObj[pId]._isBlockedWidth = width;
        this.polyObj[pId]._isBlockedHeight = height;
        this._fixSplitters();
    };
    this._fixSplitters = function () {
        for (var q = 0; q < this.sepVer.length; q++) {
            var data = this._findDockCellsVer(this.sepVer[q]);
            if (data[0] == null || data[1] == null) {
                if (this.sepVer[q].className != "dhtmlxLayoutPolySplitterVerInactive") {
                    this.sepVer[q].className = "dhtmlxLayoutPolySplitterVerInactive";
                }
            } else {
                if (this.sepVer[q].className != "dhtmlxLayoutPolySplitterVer") {
                    this.sepVer[q].className = "dhtmlxLayoutPolySplitterVer";
                }
            }
        }
        ;
        for (var q = 0; q < this.sepHor.length; q++) {
            var data = this._findDockCellsHor(this.sepHor[q]);
            if (data[0] == null || data[1] == null) {
                if (this.sepHor[q].className != "dhtmlxLayoutPolySplitterHorInactive") {
                    this.sepHor[q].className = "dhtmlxLayoutPolySplitterHorInactive";
                }
            } else {
                if (this.sepHor[q].className != "dhtmlxLayoutPolySplitterHor") {
                    this.sepHor[q].className = "dhtmlxLayoutPolySplitterHor";
                }
            }
        }
    };
    this._fixIcons = function () {
        for (var a in this.polyObj) {
            var data = this.polyObj[a]._rowData;
            var cps = this.polyObj[a]._collapsed;
            var idx = -1;
            for (var q = 0; q < data.length; q++) {
                if (typeof(data[q]) == "object") {
                } else {
                    if (data[q] == a) {
                        idx = q;
                    }
                }
            }
            ;
            var newIcon = null;
            if (idx != -1) {
                for (var q = idx + 1; q < data.length; q++) {
                    if (typeof(data[q]) == "object") {
                        newIcon = (this.polyObj[a]._resize == "ver" ? (cps ? "b" : "t") : (cps ? "r" : "l"));
                    } else if (this.polyObj[data[q]]._collapsed == false) {
                        newIcon = (this.polyObj[a]._resize == "ver" ? (cps ? "b" : "t") : (cps ? "r" : "l"));
                    }
                }
                ;
                if (newIcon == null && idx >= 1) {
                    for (var q = idx - 1; q >= 0; q--) {
                        if (typeof(data[q]) == "object") {
                            newIcon = (this.polyObj[a]._resize == "ver" ? (cps ? "t" : "b") : (cps ? "l" : "r"));
                        } else if (this.polyObj[data[q]]._collapsed == false) {
                            newIcon = (this.polyObj[a]._resize == "ver" ? (cps ? "t" : "b") : (cps ? "l" : "r"));
                        }
                    }
                }
            }
            ;
            if (newIcon != null) {
                var dir = this.polyObj[a]._resize;
                this.polyObj[a].childNodes[0].childNodes[0].childNodes[4].className = "dhtmlxInfoButtonShowHide_" + dir + " dhxLayoutButton_" + this.skin + "_" + dir + (this.polyObj[a]._collapsed ? "2" : "1") + newIcon;
            }
        }
    };
    this._defineWindowMinDimension = function (win, inLayout) {
        if (inLayout == true) {
            var dim = new Array();
            dim[0] = parseInt(win.style.width);
            dim[1] = parseInt(win.style.height);
        } else {
            var dim = win.getDimension();
            if (dim[0] == "100%") {
                dim[0] = win.offsetWidth;
            }
            ;
            if (dim[1] == "100%") {
                dim[1] = win.offsetHeight;
            }
        }
        ;
        var hor = that._getNearestParents("hor");
        var ver = that._getNearestParents("ver");
        if (!inLayout) {
            var resH = new Array();
            var resV = new Array();
            for (var a in hor) {
                resH[resH.length] = a;
            }
            ;
            for (var a in ver) {
                resV[resV.length] = a;
            }
            ;
            that._checkAlterMinSize(new Array(resH, resV));
            var hor2 = {};
            var ver2 = {};
            for (var q = 0; q < that._alterSizes.length; q++) {
                var a = that._alterSizes[q][0];
                var w = that._alterSizes[q][1];
                var h = that._alterSizes[q][2];
                if (hor2[a] == null) {
                    hor2[a] = w;
                } else {
                    if (w > hor2[a]) {
                        hor2[a] = w;
                    }
                }
                ;
                if (ver2[a] == null) {
                    ver2[a] = h;
                } else {
                    if (h > ver2[a]) {
                        ver2[a] = h;
                    }
                }
            }
            ;
            for (var a in hor) {
                if (hor2[a] != null) {
                    hor[a] = hor[a] - hor2[a] + that._minWidth;
                }
            }
            ;
            for (var a in ver) {
                if (ver2[a] != null) {
                    ver[a] = ver[a] - ver2[a] + that._minHeight - (that.polyObj[a].childNodes[0].style.display != "none" ? that.skinParams[that.skin]["cpanel_height"] : 0);
                }
            }
        }
        ;
        var minWidth = 65536;
        for (var a in hor) {
            if (hor[a] < minWidth) {
                minWidth = hor[a];
            }
        }
        ;
        minWidth = minWidth - that._minWidth;
        minWidth = dim[0] - minWidth;
        if (minWidth < that._dimension[0] && !inLayout) {
            minWidth = that._dimension[0];
        }
        ;
        var minHeight = 65536;
        for (var a in ver) {
            if (ver[a] < minHeight) {
                minHeight = ver[a];
            }
        }
        ;
        minHeight = minHeight - that._minHeight;
        minHeight = dim[1] - minHeight;
        if (minHeight < that._dimension[1] && !inLayout) {
            minHeight = that._dimension[1];
        }
        ;
        if (inLayout == true)return ["", minWidth, minHeight];
        win.setMinDimension(minWidth, minHeight);
    };
    this._getNearestParents = function (resize) {
        var data = (resize == "hor" ? this._autoHor : this._autoVer);
        var pool = {};
        for (var q = 0; q < data.length; q++) {
            var id = data[q];
            if (this.polyObj[id]._collapsed == true && this.polyObj[id]._resize == resize) {
                var rowData = this.polyObj[id]._rowData;
                var e = -1;
                for (var w = 0; w < rowData.length; w++) {
                    if (typeof(rowData[w]) == "object") {
                        e = w;
                    } else {
                        if (rowData[w] == id)e = w;
                    }
                }
                ;
                var r = e;
                id = null;
                if (e > 0) {
                    for (var w = e - 1; w >= 0; w--) {
                        if (typeof(rowData[w]) == "object") {
                            id = rowData[w];
                        } else {
                            if (this.polyObj[rowData[w]]._collapsed == false && id == null) {
                                id = rowData[w];
                            }
                        }
                    }
                }
                ;
                if (id == null) {
                    for (var w = r; w < rowData.length; w++) {
                        if (typeof(rowData[w]) == "object") {
                            id = rowData[w];
                        } else {
                            if (this.polyObj[rowData[w]]._collapsed == false && id == null) {
                                id = rowData[w];
                            }
                        }
                    }
                }
            }
            ;
            if (id != null) {
                if (typeof(id) == "string") {
                    id = new Array(id);
                }
                ;
                for (var w = 0; w < id.length; w++) {
                    pool[id[w]] = parseInt(resize == "hor" ? this.polyObj[id[w]].style.width : this.polyObj[id[w]].style.height);
                }
            }
        }
        ;
        return pool;
    };
    this.setSizes = function (skipAdjust) {
        if (!this.base.offsetParent)return;
        if (this.cont && skipAdjust !== false)this.cont.obj.adjustContent(this.cont.obj, this._mTop, null, null, this._mBottom);
        var xw = this.base.offsetParent.offsetWidth - this.base.offsetWidth + (this._baseWFix != null ? this._baseWFix : 0);
        var xh = this.base.offsetParent.offsetHeight - this.base.offsetHeight + (this._baseHFix != null ? this._baseHFix : 0);
        this.base.style.width = parseInt(this.base.style.width) + xw + "px";
        this.base.style.height = parseInt(this.base.style.height) + xh + "px";
        var both = {};
        for (var a in this._getNearestParents("hor")) {
            this.polyObj[a].style.width = Math.max(0, parseInt(this.polyObj[a].style.width) + xw) + "px";
            this.polyObj[a].childNodes[0].style.width = this.polyObj[a].style.width;
            both[a] = 1;
        }
        ;
        for (var a in this._getNearestParents("ver")) {
            this.polyObj[a].style.height = Math.max(0, parseInt(this.polyObj[a].style.height) + xh) + "px";
            this.polyObj[a].childNodes[0].style.height = this.polyObj[a].style.height;
            both[a] = 1;
        }
        ;
        for (var a in both) {
            this.polyObj[a].adjustContent(this.polyObj[a].childNodes[0], (this.polyObj[a]._noHeader ? 0 : this.skinParams[this.skin]["cpanel_height"]));
            this.polyObj[a].updateNestedObjects();
        }
        ;
        this.callEvent("onResizeFinish", []);
        return;
    };
    dhtmlxEventable(this);
    this._init();
};
dhtmlXLayoutObject.prototype.unload = function (removeParent) {
    if (_isIE) {
        document.body.detachEvent("onselectstart", this._doOnSelectStart);
        document.body.detachEvent("onmousemove", this._doOnMouseMove);
        document.body.detachEvent("onmouseup", this._doOnMouseUp);
    } else {
        document.body.removeEventListener("mousemove", this._doOnMouseMove, false);
        document.body.removeEventListener("mouseup", this._doOnMouseUp, false);
    }
    ;
    this._doOnSelectStart = null;
    this._doOnMouseMove = null;
    this._doOnMouseUp = null;
    for (var a in this.polyObj) {
        var p = this.polyObj[a];
        p._isCell = null;
        p.skin = null;
        p.getId = null;
        p.getIndex = null;
        p.showHeader = null;
        p.hideHeader = null;
        p.isHeaderVisible = null;
        p.setText = null;
        p.getText = null;
        p.expand = null;
        p.collapse = null;
        p.isCollapsed = null;
        p.dock = null;
        p.undock = null;
        p.setWidth = null;
        p.getWidth = null;
        p.setHeight = null;
        p.getHeight = null;
        p.fixSize = null;
        p.progressOn = null;
        p.progressOff = null;
        p._doOnAttachMenu = null;
        p._doOnAttachToolbar = null;
        p._doOnAttachStatusBar = null;
        p._collapsed = null;
        p._idd = null;
        p._ind = null;
        p._rowData = null;
        p._dir = null;
        p._initCPanel = null;
        p._minW = null;
        p._minH = null;
        p._resize = null;
        p._savedH = null;
        p._savedW = null;
        p.ondblclick = null;
        var bar = p.childNodes[0].childNodes[0];
        bar.className = "";
        bar._dockCell = null;
        bar._resize = null;
        bar._h = null;
        bar.ondblclick = null;
        bar.childNodes[4].onclick = null;
        for (var r = 0; r < bar.childNodes.length; r++)bar.childNodes[r].onselectstart = null;
        while (bar.childNodes.length > 0)bar.removeChild(bar.childNodes[0]);
        bar.parentNode.removeChild(bar);
        bar = null;
        p._dhxContDestruct();
        p._dhxContDestruct = null;
        p.removeChild(p.childNodes[0]);
        p.parentNode.removeChild(p);
        p = null;
    }
    ;
    for (var a in this.polyObj)this.polyObj[a] = null;
    for (var q = 0; q < this.items.length; q++)this.items[q] = null;
    this.polyObj = null;
    this.items = null;
    var t = this.tpl.childNodes[0];
    while (t.childNodes.length > 0) {
        while (t.childNodes[0].childNodes.length > 0) {
            var r = t.childNodes[0].childNodes[0];
            r._top = null;
            r._bottom = null;
            r._left = null;
            r._right = null;
            r._dblClick = null;
            r._isSep = null;
            r._dir = null;
            r._lastClick = null;
            r.ondblclick = null;
            r.onmousedown = null;
            r.onmouseup = null;
            r.onselectstart = null;
            while (r.childNodes.length > 0)r.removeChild(r.childNodes[0]);
            r.parentNode.removeChild(r);
            r = null;
        }
        ;
        t.removeChild(t.childNodes[0]);
    }
    ;
    t.parentNode.removeChild(t);
    t = null;
    this.tpl.parentNode.removeChild(this.tpl);
    this.tpl = null;
    for (var a in this.sepHor)this.sepHor[a] = null;
    for (var a in this.sepVer)this.sepVer[a] = null;
    this.sepHor = null;
    this.sepVer = null;
    if (this._ha) {
        this.detachEvent(this._haEv);
        this._haEv = null;
        while (this._ha.childNodes.length > 0)this._ha.removeChild(this._ha.childNodes[0]);
        this._ha.parentNode.removeChild(this._ha);
        this._ha = null;
    }
    ;
    if (this._fa) {
        this.detachEvent(this._faEv);
        this._faEv = null;
        while (this._fa.childNodes.length > 0)this._fa.removeChild(this._fa.childNodes[0]);
        this._fa.parentNode.removeChild(this._fa);
        this._fa = null;
    }
    ;
    this.attachHeader = null;
    this.attachFooter = null;
    this._autoHor = null;
    this._autoVer = null;
    this._availAutoSize = null;
    this._dimension = null;
    this._effects = null;
    this._layoutView = null;
    this._mBottom = null;
    this._mTop = null;
    this._minWidth = null;
    this._minHeight = null;
    this._resFunc = null;
    this._resObj = null;
    this._resX = null;
    this._resY = null;
    this._colsRatio = null;
    this._rowsRatio = null;
    this._totalCols = null;
    this._totalRows = null;
    this._xmlLoader = null;
    this.w = null;
    this.h = null;
    this.imagePath = null;
    this.skin = null;
    this.skinParams = null;
    this.tplData = null;
    this.tplSizes = null;
    this._CPanelBtnsWidth = null;
    this._CPanelHeight = null;
    if (this.sizer.parentNode)this.sizer.parentNode.removeChild(this.sizer);
    this.sizer = null;
    this._alterSizes = null;
    this._attachSizer = null;
    this._buildSurface = null;
    this._changeCPanelText = null;
    this._checkAlterMinSize = null;
    this._collapse = null;
    this._collapseEffect = null;
    this._collectResAreaData = null;
    this._defineWindowMinDimension = null;
    this._doCollapse = null;
    this._doExpand = null;
    this._expand = null;
    this._expandEffect = null;
    this._findDockCellsHor = null;
    this._findDockCellsVer = null;
    this._fixIcons = null;
    this._fixPositionInWin = null;
    this._fixSize = null;
    this._fixSplitters = null;
    this._getNearestParents = null;
    this._hideCovers = null;
    this._init = null;
    this._initWindows = null;
    this._isCollapsed = null;
    this._isResizable = null;
    this._progressControl = null;
    this._progressControlGlobal = null;
    this._resizeHor = null;
    this._resizeStop = null;
    this._resizeVer = null;
    this._resAreaData = null;
    this._setH = null;
    this._setHeight = null;
    this._setW = null;
    this._setWidth = null;
    this._showCovers = null;
    this._xmlParser = null;
    this.attachEvent = null;
    this.attachMenu = null;
    this.attachStatusBar = null;
    this.attachToolbar = null;
    this.callEvent = null;
    this.cells = null;
    this.checkEvent = null;
    this.detachEvent = null;
    this.dockWindow = null;
    this.eventCatcher = null;
    this.forEachItem = null;
    this.getEffect = null;
    this.getIdByIndex = null;
    this.getIndexById = null;
    this.getText = null;
    this.hidePanel = null;
    this.isPanelVisible = null;
    this.listAutoSizes = null;
    this.listViews = null;
    this.progressOff = null;
    this.progressOn = null;
    this.setAutoSize = null;
    this.setEffect = null;
    this.setImagePath = null;
    this.setSizes = null;
    this.setSkin = null;
    this.setText = null;
    this.showPanel = null;
    this.unDockWindow = null;
    this.unload = null;
    this.updateNestedObjectsArray = null;
    this.setCollapsedText = null;
    this.attachMenu = null;
    this.attachToolbar = null;
    this.attachStatusBar = null;
    this.detachMenu = null;
    this.detachToolbar = null;
    this.detachStatusBar = null;
    this.showMenu = null;
    this.showToolbar = null;
    this.showStatusBar = null;
    this.hideMenu = null;
    this.hideToolbar = null;
    this.hideStatusBar = null;
    this._cells = null;
    this._autosize = null;
    this._effect = null;
    this.dhx_SeverCatcherPath = null;
    this._autodetectSkin = null;
    this._doOnDoubleClick = null;
    this._dblClickTM = null;
    this._collapsedH = null;
    this._collapsedW = null;
    this._minWLAlter = null;
    this._minWRAlter = null;
    this._minHBAlter = null;
    this._minHTAlter = null;
    this._resXStart = null;
    this._resYStart = null;
    this._resXMaxWidthLeft = null;
    this._resXMaxWidthRight = null;
    this._resYMaxHeightTop = null;
    this._resYMaxHeightBottom = null;
    if (this.obj) {
        this.obj.parentNode.removeChild(this.obj);
        this.obj = null;
    }
    ;
    if (this.base) {
        if (this.base == document.body) {
        } else {
            this.base.parentNode.removeChild(this.base);
            this.base = null;
        }
    }
    ;
    if (this.dhxWins) {
        this.dhxWins.unload();
        this.dhxWins = null;
        this.dhxWinsIdPrefix = null;
    }
    ;
    if (this._doOnResizeStart) {
        if (_isIE) {
            window.detachEvent("onresize", this._doOnResizeStart);
        } else {
            window.removeEventListener("resize", this._doOnResizeStart, false);
        }
        ;
        this._doOnResizeStart = null;
        this._doOnResizeEnd = null;
        this._tmTime = null;
    }
    ;
    this.detachAllEvents();
    this.detachAllEvents = null;
};
dhtmlXLayoutObject.prototype.tplData = {"1C": '<layout><autosize hor="a" ver="a" rows="1" cols="1"/><table data="a"/><row><cell obj="a" wh="1,1" resize="ver" neighbors="a"/></row></layout>',
    "2E": '<layout><autosize hor="a;b" ver="b" rows="2" cols="1"/><table data="a;b"/><row><cell obj="a" wh="1,2" resize="ver" neighbors="a;b"/></row><row sep="true"><cell sep="hor" top="a" bottom="b" dblclick="a"/></row><row><cell obj="b" wh="1,2" resize="ver" neighbors="a;b"/></row></layout>',
    "2U": '<layout><autosize hor="b" ver="a;b" rows="1" cols="2"/><table data="a,b"/><row><cell obj="a" wh="2,1" resize="hor" neighbors="a;b"/><cell sep="ver" left="a" right="b"/><cell obj="b" wh="2,1" resize="hor" neighbors="a;b"/></row></layout>',

    "3E": '<layout><autosize hor="a;b;c" ver="c" rows="3" cols="1"/><table data="a;b;c"/><row><cell obj="a" wh="1,3" resize="ver" neighbors="a;b;c"/></row><row sep="yes"><cell sep="hor" top="a" bottom="b;c" dblclick="a"/></row><row><cell obj="b" wh="1,3" resize="ver" neighbors="a;b;c"/></row><row sep="yes"><cell sep="hor" top="a;b" bottom="c" dblclick="b"/></row><row><cell obj="c" wh="1,3" resize="ver" neighbors="a;b;c"/></row></layout>',
    "3W": '<layout><autosize hor="c" ver="a;b;c" rows="1" cols="3"/><table data="a,b,c"/><row><cell obj="a" wh="3,1" resize="hor" neighbors="a;b;c"/><cell sep="ver" left="a" right="b;c" dblclick="a"/><cell obj="b" wh="3,1" resize="hor" neighbors="a;b;c"/><cell sep="ver" left="a;b" right="c" dblclick="b"/><cell obj="c" wh="3,1" resize="hor" neighbors="a;b;c"/></row></layout>',
    "3J": '<layout><autosize hor="b" ver="b;c" rows="2" cols="2"/><table data="a,b;c,b"/><row><cell obj="a" wh="2,2" resize="ver" neighbors="a;c"/><cell sep="ver" left="a,c" right="b" dblclick="b" rowspan="3"/><cell obj="b" wh="2,1" resize="hor" neighbors="a,c;b" rowspan="3"/></row><row sep="yes"><cell sep="hor" top="a" bottom="c" dblclick="a"/></row><row><cell obj="c" wh="2,2" resize="ver" neighbors="a;c"/></row></layout>',
    "3T": '<layout><autosize hor="a;c" ver="b;c" rows="2" cols="2"/><table data="a,a;b,c"/><row><cell obj="a" wh="1,2" resize="ver" neighbors="a;b,c" colspan="3"/></row><row sep="true"><cell sep="hor" top="a" bottom="b,c" dblclick="a" colspan="3"/></row><row><cell obj="b" wh="2,2" resize="hor" neighbors="b;c"/><cell sep="ver" left="b" right="c" dblclick="b"/><cell obj="c" wh="2,2" resize="hor" neighbors="b;c"/></row></layout>',
    "3L": '<layout><autosize hor="b;c" ver="a;c" rows="2" cols="2"/><table data="a,b;a,c"/><row><cell obj="a" wh="2,1" resize="hor" neighbors="a;b,c" rowspan="3"/><cell sep="ver" left="a" right="b,c" dblclick="a" rowspan="3"/><cell obj="b" wh="2,2" resize="ver" neighbors="b;c"/></row><row sep="true"><cell sep="hor" top="b" dblclick="b" bottom="c"/></row><row><cell obj="c" wh="b,2" resize="ver" neighbors="b;c"/></row></layout>',
    "3U": '<layout><autosize hor="b;c" ver="c" rows="2" cols="2"/><table data="a,b;c,c"/><row><cell obj="a" wh="2,2" resize="hor" neighbors="a;b"/><cell sep="ver" left="a" right="b" dblclick="a"/><cell obj="b" wh="2,2" resize="hor" neighbors="a;b"/></row><row sep="true"><cell sep="hor" top="a,b" bottom="c" dblclick="c" colspan="3"/></row><row><cell obj="c" wh="1,2" resize="ver" neighbors="a,b;c" colspan="3"/></row></layout>',

    "4H": '<layout><autosize hor="d" ver="a;c;d" rows="2" cols="3"/><table data="a,b,d;a,c,d"/><row><cell obj="a" wh="3,1" resize="hor" neighbors="a;b,c;d" rowspan="3"/><cell sep="ver" left="a" right="b,c;d" dblclick="a" rowspan="3"/><cell obj="b" wh="3,2" resize="ver" neighbors="b;c"/><cell sep="ver" left="a;b,c" right="d" dblclick="d" rowspan="3"/><cell obj="d" wh="3,1" resize="hor" neighbors="a;b,c;d" rowspan="3"/></row><row sep="true"><cell sep="hor" top="b" dblclick="b" bottom="c"/></row><row><cell obj="c" wh="3,2" resize="ver" neighbors="b;c"/></row></layout>',
    "4I": '<layout><autosize hor="a;c;d" ver="d" rows="3" cols="2"/><table data="a,a;b,c;d,d"/><row><cell obj="a" wh="1,3" resize="ver" neighbors="a;b,c;d" colspan="3"/></row><row sep="true"><cell sep="hor" top="a" bottom="b,c;d" dblclick="a" colspan="3"/></row><row><cell obj="b" wh="2,3" resize="hor" neighbors="b;c"/><cell sep="ver" left="b" dblclick="b" right="c"/><cell obj="c" wh="2,3" resize="hor" neighbors="b;c"/></row><row sep="true"><cell sep="hor" top="a;b,c" bottom="d" dblclick="d" colspan="3"/></row><row><cell obj="d" wh="1,3" resize="ver" neighbors="a;b,c;d" colspan="3"/></row></layout>',
    "4T": '<layout><autosize hor="a;d" ver="b;c;d" rows="2" cols="3"/><table data="a,a,a;b,c,d"/><row><cell obj="a" wh="1,2" resize="ver" neighbors="a;b,c,d" colspan="5"/></row><row sep="true"><cell sep="hor" top="a" bottom="b,c,d" dblclick="a" colspan="5"/></row><row><cell obj="b" wh="3,2" resize="hor" neighbors="b;c;d"/><cell sep="ver" left="b" right="c;d" dblclick="b"/><cell obj="c" wh="3,2" resize="hor" neighbors="b;c;d"/><cell sep="ver" left="b;c" right="d" dblclick="c"/><cell obj="d" wh="3,2" resize="hor" neighbors="b;c;d"/></row></layout>',
    "4U": '<layout><autosize hor="c;d" ver="d" rows="2" cols="3"/><table data="a,b,c;d,d,d"/><row><cell obj="a" wh="3,2" resize="hor" neighbors="a;b;c"/><cell sep="ver" left="a" right="b;c" dblclick="a"/><cell obj="b" wh="3,2" resize="hor" neighbors="a;b;c"/><cell sep="ver" left="a;b" right="c" dblclick="b"/><cell obj="c" wh="3,2" resize="hor" neighbors="a;b;c"/></row><row sep="true"><cell sep="hor" top="a,b,c" bottom="d" dblclick="d" colspan="5"/></row><row><cell obj="d" wh="1,2" resize="ver" neighbors="a,b,c;d" colspan="5"/></row></layout>',

    "5H": '<layout><autosize hor="b;c;d" ver="a;c;e" rows="3" cols="3"/><table data="a,b,e;a,c,e;a,d,e"/><row><cell obj="a" wh="3,1" resize="hor" neighbors="a;b,c,d" rowspan="5"/><cell sep="ver" left="a" right="b,c,d;e" dblclick="a" rowspan="5"/><cell obj="b" wh="3,3" resize="ver" neighbors="b;c;d"/><cell sep="ver" left="a;b,c,d" right="e" dblclick="e" rowspan="5"/><cell obj="e" wh="3,1" resize="hor" neighbors="b,c,d;e" rowspan="5"/></row><row sep="true"><cell sep="hor" top="b" dblclick="b" bottom="c;d"/></row><row><cell obj="c" wh="3,3" resize="ver" neighbors="b;c;d"/></row><row sep="true"><cell sep="hor" top="b;c" dblclick="c" bottom="d"/></row><row><cell obj="d" wh="3,3" resize="ver" neighbors="b;c;d"/></row></layout>',
    "5I": '<layout><autosize hor="a;d;e" ver="e" rows="3" cols="3"/><table data="a,a,a;b,c,d;e,e,e"/><row><cell obj="a" wh="1,3" resize="ver" neighbors="a;b,c,d;e" colspan="5"/></row><row sep="match"><cell sep="hor" top="a" bottom="b,c,d;e" dblclick="a" colspan="5"/></row><row><cell obj="b" wh="3,3" resize="hor" neighbors="b;c;d"/><cell sep="ver" left="b" right="c;d" dblclick="b"/><cell obj="c" wh="3,3" resize="hor" neighbors="b;c;d"/><cell sep="ver" left="b;c" right="d" dblclick="c"/><cell obj="d" wh="3,3" resize="hor" neighbors="b;c;d"/></row><row sep="match"><cell sep="hor" top="a;b,c,d" bottom="e" dblclick="e" colspan="5"/></row><row><cell obj="e" wh="1,3" resize="ver" neighbors="a;b,c,d;e" colspan="5"/></row></layout>',

    "6I": '<layout><autosize hor="a;e;f" ver="f" rows="3" cols="4"/><table data="a,a,a,a;b,c,d,e;f,f,f,f"/><row><cell obj="a" wh="1,3" resize="ver" neighbors="a;b,c,d,e;f" colspan="7"/></row><row sep="true"><cell sep="hor" top="a" bottom="b,c,d,e;f" dblclick="a" colspan="7"/></row><row><cell obj="b" wh="4,3" resize="hor" neighbors="b;c;d;e"/><cell sep="ver" left="b" right="c;d;e" dblclick="b"/><cell obj="c" wh="4,3" resize="hor" neighbors="b;c;d;e"/><cell sep="ver" left="b;c" right="d;e" dblclick="c"/><cell obj="d" wh="4,3" resize="hor" neighbors="b;c;d;e"/><cell sep="ver" left="b;c;d" right="e" dblclick="d"/><cell obj="e" wh="4,3" resize="hor" neighbors="b;c;d;e"/></row><row sep="true"><cell sep="hor" top="a;b,c,d,e" bottom="f" dblclick="f" colspan="7"/></row><row><cell obj="f" wh="1,3" resize="ver" neighbors="a;b,c,d,e;f" colspan="7"/></row></layout>'
};
dhtmlXLayoutObject.prototype._availAutoSize = {"1C_hor": new Array("a"),
    "1C_ver": new Array("a"),
    "2E_hor": new Array("a;b"),
    "2E_ver": new Array("a", "b"),
    "2U_hor": new Array("a", "b"),
    "2U_ver": new Array("a;b"),
    "3E_hor": new Array("a;b;c"),
    "3E_ver": new Array("a", "b", "c"),
    "3W_hor": new Array("a", "b", "c"),
    "3W_ver": new Array("a;b;c"),
    "3J_hor": new Array("a;c", "b"),
    "3J_ver": new Array("a;b", "c;b"),
    "3T_hor": new Array("a;b", "a;c"),
    "3T_ver": new Array("a", "b;c"),
    "3L_hor": new Array("a", "b;c"),
    "3L_ver": new Array("a;b", "a;c"),
    "3U_hor": new Array("a;c", "b;c"),
    "3U_ver": new Array("a;b", "c"),
    "4H_hor": new Array("a", "b;c", "d"),
    "4H_ver": new Array("a;b;d", "a;c;d"),
    "4I_hor": new Array("a;b;d", "a;c;d"),
    "4I_ver": new Array("a", "b;c", "d"),
    "4T_hor": new Array("a;b", "a;c", "a;d"),
    "4T_ver": new Array("a", "b;c;d"),
    "4U_hor": new Array("a;d", "b;d", "c;d"),
    "4U_ver": new Array("a;b;c", "d"),
    "5H_hor": new Array("a", "b;c;d", "e"),
    "5H_ver": new Array("a;b;e", "a;c;e", "a;d;e"),
    "5I_hor": new Array("a;b;e", "a;c;e", "a;d;e"),
    "5I_ver": new Array("a", "b;c;d", "e"),
    "6I_hor": new Array("a;b;f", "a;c;f", "a;d;f", "a;e;f"),
    "6I_ver": new Array("a", "b;c;d;e", "f")
};
dhtmlXLayoutObject.prototype.setCollapsedText = function (cell, text) {
    if (!this.polyObj[cell])return;
    var bar = this.polyObj[cell].childNodes[0].childNodes[0];
    if (bar.childNodes[bar.childNodes.length - 1]._ct === true) {
        var p = bar.childNodes[bar.childNodes.length - 1];
    } else {
        var p = document.createElement("DIV");
        p._ct = true;
        p.className = "dhtmlxInfoBarLabel_collapsed_" + this.polyObj[cell]._resize;
        bar.appendChild(p);
    }
    ;
    p.innerHTML = text;
    bar = null;
};
dhtmlXLayoutObject.prototype.i18n = {dhxcontalert: "dhtmlxcontainer.js is missed on the page",
    collapse: "Collapse",
    expand: "Expand",
    dock: "Dock",
    undock: "UnDock"
};
(function () {
    dhtmlx.extend_api("dhtmlXLayoutObject", {_init: function (obj) {
        return [obj.parent, obj.pattern, obj.skin];
    },
        image_path: "setImagePath",
        effect: "_effect",
        cells: "_cells",
        autosize: "_autosize"
    }, {_cells: function (arr) {
        for (var q = 0; q < arr.length; q++) {
            var data = arr[q];
            var cell = this.cells(data.id);
            if (cell) {
                if (data.height)cell.setHeight(data.height);
                if (data.width)cell.setWidth(data.width);
                if (data.text)cell.setText(data.text);
                if (data.collapse)cell.collapse();
                if (data.fix_size)cell.fixSize(data.fix_size[0], data.fix_size[1]);
                if (data.header === false)cell.hideHeader();
            }
        }
    },
        _autosize: function (arr) {
            this.setAutoSize(arr[0], arr[1]);
        },
        _effect: function (data) {
            if (data.collapse)this.setEffect("collapse", data.collapse);
            if (data.resize)this.setEffect("resize", data.resize);
            if (data.highlight)this.setEffect("highlight", data.highlight);
        }});
})();
dhtmlXLayoutObject.prototype.attachHeader = function (obj) {
    if (this._ha)return;
    if (typeof(obj) != "object") obj = document.getElementById(obj);
    var ofsH = obj.offsetHeight + (this.skin == "dhx_web" ? 9 : 2) + 2;
    this.cont.obj._offsetTop = ofsH;
    this.cont.obj._offsetHeight = this.cont.obj._offsetHeight - ofsH;
    this.setSizes();
    this._ha = document.createElement("DIV");
    this._ha.style.position = "absolute";
    this._ha.style.top = "2px";
    this._ha.style.left = this.cont.obj.vs[this.cont.obj.av].dhxcont.style.left;
    this._ha.style.width = this.cont.obj.vs[this.cont.obj.av].dhxcont.style.width;
    this._ha.style.height = obj.offsetHeight + "px";
    document.body.appendChild(this._ha);
    this._ha.appendChild(obj);
    this._haEv = this.attachEvent("onResizeFinish", function () {
        this._ha.style.width = this.cont.obj.vs[this.cont.obj.av].dhxcont.style.width;
    });
};
dhtmlXLayoutObject.prototype.attachFooter = function (obj) {
    if (this._fa)return;
    if (typeof(obj) != "object") obj = document.getElementById(obj);
    var ofsH = obj.offsetHeight + (this.skin == "dhx_web" ? 9 : 2) - 2;
    this.cont.obj._offsetHeight = this.cont.obj._offsetHeight - ofsH;
    this.setSizes();
    this._fa = document.createElement("DIV");
    this._fa.style.position = "absolute";
    this._fa.style.bottom = "2px";
    this._fa.style.left = this.cont.obj.vs[this.cont.obj.av].dhxcont.style.left;
    this._fa.style.width = this.cont.obj.vs[this.cont.obj.av].dhxcont.style.width;
    this._fa.style.height = obj.offsetHeight + "px";
    document.body.appendChild(this._fa);
    this._fa.appendChild(obj);
    this._faEv = this.attachEvent("onResizeFinish", function () {
        this._fa.style.width = this.cont.obj.vs[this.cont.obj.av].dhxcont.style.width;
    });
};
function dhtmlXContainer(obj) {
    var that = this;
    this.obj = obj;
    this.dhxcont = null;
    this.st = document.createElement("DIV");
    this.st.style.position = "absolute";
    this.st.style.left = "-200px";
    this.st.style.top = "0px";
    this.st.style.width = "100px";
    this.st.style.height = "1px";
    this.st.style.visibility = "hidden";
    this.st.style.overflow = "hidden";
    document.body.insertBefore(this.st, document.body.childNodes[0]);
    this.obj._getSt = function () {
        return that.st;
    };
    this.obj.dv = "def";
    this.obj.av = this.obj.dv;
    this.obj.cv = this.obj.av;
    this.obj.vs = {};
    this.obj.vs[this.obj.av] = {};
    this.obj.view = function (name) {
        if (!this.vs[name]) {
            this.vs[name] = {};
            this.vs[name].dhxcont = this.vs[this.dv].dhxcont;
            var mainCont = document.createElement("DIV");
            mainCont.style.position = "relative";
            mainCont.style.left = "0px";
            mainCont.style.width = "200px";
            mainCont.style.height = "200px";
            mainCont.style.overflow = "hidden";
            that.st.appendChild(mainCont);
            this.vs[name].dhxcont.mainCont[name] = mainCont;
        }
        ;
        this.avt = this.av;
        this.av = name;
        return this;
    };
    this.obj.setActive = function () {
        if (!this.vs[this.av])return;
        this.cv = this.av;
        if (this.vs[this.avt].dhxcont == this.vs[this.avt].dhxcont.mainCont[this.avt].parentNode) {
            that.st.appendChild(this.vs[this.avt].dhxcont.mainCont[this.avt]);
            if (this.vs[this.avt].menu)that.st.appendChild(document.getElementById(this.vs[this.avt].menuId));
            if (this.vs[this.avt].toolbar)that.st.appendChild(document.getElementById(this.vs[this.avt].toolbarId));
            if (this.vs[this.avt].sb)that.st.appendChild(document.getElementById(this.vs[this.avt].sbId));
        }
        ;
        if (this._isCell) {
        }
        ;
        if (this.vs[this.av].dhxcont != this.vs[this.av].dhxcont.mainCont[this.av].parentNode) {
            this.vs[this.av].dhxcont.insertBefore(this.vs[this.av].dhxcont.mainCont[this.av], this.vs[this.av].dhxcont.childNodes[this.vs[this.av].dhxcont.childNodes.length - 1]);
            if (this.vs[this.av].menu)this.vs[this.av].dhxcont.insertBefore(document.getElementById(this.vs[this.av].menuId), this.vs[this.av].dhxcont.childNodes[0]);
            if (this.vs[this.av].toolbar)this.vs[this.av].dhxcont.insertBefore(document.getElementById(this.vs[this.av].toolbarId), this.vs[this.av].dhxcont.childNodes[(this.vs[this.av].menu ? 1 : 0)]);
            if (this.vs[this.av].sb)this.vs[this.av].dhxcont.insertBefore(document.getElementById(this.vs[this.av].sbId), this.vs[this.av].dhxcont.childNodes[this.vs[this.av].dhxcont.childNodes.length - 1]);
        }
        ;
        if (this._doOnResize)this._doOnResize();
        this.avt = null;
    };
    this.obj._viewRestore = function () {
        var t = this.av;
        if (this.avt) {
            this.av = this.avt;
            this.avt = null;
        }
        ;
        return t;
    };
    this.setContent = function (data) {
        this.obj.vs[this.obj.av].dhxcont = data;
        this.obj._init();
    };
    this.obj._init = function () {
        this.vs[this.av].dhxcont.innerHTML = "<div ida='dhxMainCont' style='position: relative;left: 0px;top: 0px;overflow: hidden;'></div>" +
            "<div ida='dhxContBlocker' class='dhxcont_content_blocker' style='display: none;'></div>";
        this.vs[this.av].dhxcont.mainCont = {};
        this.vs[this.av].dhxcont.mainCont[this.av] = this.vs[this.av].dhxcont.childNodes[0];
    };
    this.obj._genStr = function (w) {
        var s = "";
        var z = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789";
        for (var q = 0; q < w; q++)s += z.charAt(Math.round(Math.random() * (z.length - 1)));
        return s;
    };
    this.obj.setMinContentSize = function (w, h) {
        this.vs[this.av]._minDataSizeW = w;
        this.vs[this.av]._minDataSizeH = h;
    };
    this.obj._setPadding = function (p, altCss) {
        if (typeof(p) == "object") {
            this._offsetTop = p[0];
            this._offsetLeft = p[1];
            this._offsetWidth = p[2];
            this._offsetHeight = p[3];
        } else {
            this._offsetTop = p;
            this._offsetLeft = p;
            this._offsetWidth = -p * 2;
            this._offsetHeight = -p * 2;
        }
        ;
        this.vs[this.av].dhxcont.className = "dhxcont_global_content_area " + (altCss || "");
    };
    this.obj.moveContentTo = function (cont) {
        for (var a in this.vs) {
            cont.view(a).setActive();
            var pref = null;
            if (this.vs[a].grid)pref = "grid";
            if (this.vs[a].tree)pref = "tree";
            if (this.vs[a].tabbar)pref = "tabbar";
            if (this.vs[a].folders)pref = "folders";
            if (this.vs[a].layout)pref = "layout";
            if (pref != null) {
                cont.view(a).attachObject(this.vs[a][pref + "Id"]);
                cont.vs[a][pref] = this.vs[a][pref];
                cont.vs[a][pref + "Id"] = this.vs[a][pref + "Id"];
                cont.vs[a][pref + "Obj"] = this.vs[a][pref + "Obj"];
                this.vs[a][pref] = null;
                this.vs[a][pref + "Id"] = null;
                this.vs[a][pref + "Obj"] = null;
            }
            ;
            if (this.vs[a]._frame) {
                cont.vs[a]._frame = this.vs[a]._frame;
                this.vs[a]._frame = null;
            }
            ;
            if (this.vs[a].menu != null) {
                if (cont.cv == cont.av) {
                    cont.vs[cont.av].dhxcont.insertBefore(document.getElementById(this.vs[a].menuId), cont.vs[cont.av].dhxcont.childNodes[0]);
                } else {
                    cont._getSt().appendChild(document.getElementById(this.vs[a].menuId));
                }
                ;
                cont.vs[a].menu = this.vs[a].menu;
                cont.vs[a].menuId = this.vs[a].menuId;
                cont.vs[a].menuHeight = this.vs[a].menuHeight;
                this.vs[a].menu = null;
                this.vs[a].menuId = null;
                this.vs[a].menuHeight = null;
                if (this.cv == this.av && this._doOnAttachMenu)this._doOnAttachMenu("unload");
                if (cont.cv == cont.av && cont._doOnAttachMenu)cont._doOnAttachMenu("move");
            }
            ;
            if (this.vs[a].toolbar != null) {
                if (cont.cv == cont.av) {
                    cont.vs[cont.av].dhxcont.insertBefore(document.getElementById(this.vs[a].toolbarId), cont.vs[cont.av].dhxcont.childNodes[(cont.vs[cont.av].menu != null ? 1 : 0)]);
                } else {
                    cont._getSt().appendChild(document.getElementById(this.vs[a].toolbarId));
                }
                ;
                cont.vs[a].toolbar = this.vs[a].toolbar;
                cont.vs[a].toolbarId = this.vs[a].toolbarId;
                cont.vs[a].toolbarHeight = this.vs[a].toolbarHeight;
                this.vs[a].toolbar = null;
                this.vs[a].toolbarId = null;
                this.vs[a].toolbarHeight = null;
                if (this.cv == this.av && this._doOnAttachToolbar)this._doOnAttachToolbar("unload");
                if (cont.cv == cont.av && cont._doOnAttachToolbar)cont._doOnAttachToolbar("move");
            }
            ;
            if (this.vs[a].sb != null) {
                if (cont.cv == cont.av) {
                    cont.vs[cont.av].dhxcont.insertBefore(document.getElementById(this.vs[a].sbId), cont.vs[cont.av].dhxcont.childNodes[cont.vs[cont.av].dhxcont.childNodes.length - 1]);
                } else {
                    cont._getSt().appendChild(document.getElementById(this.vs[a].sbId));
                }
                ;
                cont.vs[a].sb = this.vs[a].sb;
                cont.vs[a].sbId = this.vs[a].sbId;
                cont.vs[a].sbHeight = this.vs[a].sbHeight;
                this.vs[a].sb = null;
                this.vs[a].sbId = null;
                this.vs[a].sbHeight = null;
                if (this.cv == this.av && this._doOnAttachStatusBar)this._doOnAttachStatusBar("unload");
                if (cont.cv == cont.av && cont._doOnAttachStatusBar)cont._doOnAttachStatusBar("move");
            }
            ;
            var objA = this.vs[a].dhxcont.mainCont[a];
            var objB = cont.vs[a].dhxcont.mainCont[a];
            while (objA.childNodes.length > 0)objB.appendChild(objA.childNodes[0]);
        }
        ;
        cont.view(this.av).setActive();
    };
    this.obj.adjustContent = function (parentObj, offsetTop, marginTop, notCalcWidth, offsetBottom) {
        this.vs[this.av].dhxcont.style.left = (this._offsetLeft || 0) + "px";
        this.vs[this.av].dhxcont.style.top = (this._offsetTop || 0) + offsetTop + "px";
        var cw = parentObj.clientWidth + (this._offsetWidth || 0);
        if (notCalcWidth !== true)this.vs[this.av].dhxcont.style.width = Math.max(0, cw) + "px";
        if (notCalcWidth !== true)if (this.vs[this.av].dhxcont.offsetWidth > cw)this.vs[this.av].dhxcont.style.width = Math.max(0, cw * 2 - this.vs[this.av].dhxcont.offsetWidth) + "px";
        var ch = parentObj.clientHeight + (this._offsetHeight || 0);
        this.vs[this.av].dhxcont.style.height = Math.max(0, ch - offsetTop) + (marginTop != null ? marginTop : 0) + "px";
        if (this.vs[this.av].dhxcont.offsetHeight > ch - offsetTop)this.vs[this.av].dhxcont.style.height = Math.max(0, (ch - offsetTop) * 2 - this.vs[this.av].dhxcont.offsetHeight) + "px";
        if (offsetBottom)if (!isNaN(offsetBottom)) this.vs[this.av].dhxcont.style.height = Math.max(0, parseInt(this.vs[this.av].dhxcont.style.height) - offsetBottom) + "px";
        if (this.vs[this.av]._minDataSizeH != null) {
            if (parseInt(this.vs[this.av].dhxcont.style.height) < this.vs[this.av]._minDataSizeH) this.vs[this.av].dhxcont.style.height = this.vs[this.av]._minDataSizeH + "px";
        }
        ;
        if (this.vs[this.av]._minDataSizeW != null) {
            if (parseInt(this.vs[this.av].dhxcont.style.width) < this.vs[this.av]._minDataSizeW) this.vs[this.av].dhxcont.style.width = this.vs[this.av]._minDataSizeW + "px";
        }
        ;
        if (notCalcWidth !== true) {
            this.vs[this.av].dhxcont.mainCont[this.av].style.width = this.vs[this.av].dhxcont.clientWidth + "px";
            if (this.vs[this.av].dhxcont.mainCont[this.av].offsetWidth > this.vs[this.av].dhxcont.clientWidth)this.vs[this.av].dhxcont.mainCont[this.av].style.width = Math.max(0, this.vs[this.av].dhxcont.clientWidth * 2 - this.vs[this.av].dhxcont.mainCont[this.av].offsetWidth) + "px";
        }
        ;
        var menuOffset = (this.vs[this.av].menu != null ? (!this.vs[this.av].menuHidden ? this.vs[this.av].menuHeight : 0) : 0);
        var toolbarOffset = (this.vs[this.av].toolbar != null ? (!this.vs[this.av].toolbarHidden ? this.vs[this.av].toolbarHeight : 0) : 0);
        var statusOffset = (this.vs[this.av].sb != null ? (!this.vs[this.av].sbHidden ? this.vs[this.av].sbHeight : 0) : 0);
        this.vs[this.av].dhxcont.mainCont[this.av].style.height = this.vs[this.av].dhxcont.clientHeight + "px";
        if (this.vs[this.av].dhxcont.mainCont[this.av].offsetHeight > this.vs[this.av].dhxcont.clientHeight)this.vs[this.av].dhxcont.mainCont[this.av].style.height = Math.max(0, this.vs[this.av].dhxcont.clientHeight * 2 - this.vs[this.av].dhxcont.mainCont[this.av].offsetHeight) + "px";
        this.vs[this.av].dhxcont.mainCont[this.av].style.height = Math.max(0, parseInt(this.vs[this.av].dhxcont.mainCont[this.av].style.height) - menuOffset - toolbarOffset - statusOffset) + "px";
    };
    this.obj.coverBlocker = function () {
        return this.vs[this.av].dhxcont.childNodes[this.vs[this.av].dhxcont.childNodes.length - 1];
    };
    this.obj.showCoverBlocker = function () {
        this.coverBlocker().style.display = "";
    };
    this.obj.hideCoverBlocker = function () {
        this.coverBlocker().style.display = "none";
    };
    this.obj.updateNestedObjects = function () {
        if (this.vs[this.av].grid) {
            this.vs[this.av].grid.setSizes();
        }
        ;
        if (this.vs[this.av].sched) {
            this.vs[this.av].sched.setSizes();
        }
        ;
        if (this.vs[this.av].tabbar) {
            this.vs[this.av].tabbar.adjustOuterSize();
        }
        ;
        if (this.vs[this.av].folders) {
            this.vs[this.av].folders.setSizes();
        }
        ;
        if (this.vs[this.av].editor) {
            if (!_isIE)this.vs[this.av].editor._prepareContent(true);
            this.vs[this.av].editor.setSizes();
        }
        ;
        if (this.vs[this.av].layout) {
            if (this.vs[this.av]._isAcc && this.vs[this.av].skin == "dhx_skyblue") {
                this.vs[this.av].layoutObj.style.width = parseInt(this.vs[this.av].dhxcont.mainCont[this.av].style.width) + 2 + "px";
                this.vs[this.av].layoutObj.style.height = parseInt(this.vs[this.av].dhxcont.mainCont[this.av].style.height) + 2 + "px";
            } else {
                this.vs[this.av].layoutObj.style.width = this.vs[this.av].dhxcont.mainCont[this.av].style.width;
                this.vs[this.av].layoutObj.style.height = this.vs[this.av].dhxcont.mainCont[this.av].style.height;
            }
            ;
            this.vs[this.av].layout.setSizes();
        }
        ;
        if (this.vs[this.av].accordion != null) {
            if (this.vs[this.av].skin == "dhx_web") {
                this.vs[this.av].accordionObj.style.width = parseInt(this.vs[this.av].dhxcont.mainCont[this.av].style.width) + "px";
                this.vs[this.av].accordionObj.style.height = parseInt(this.vs[this.av].dhxcont.mainCont[this.av].style.height) + "px";
            } else {
                this.vs[this.av].accordionObj.style.width = parseInt(this.vs[this.av].dhxcont.mainCont[this.av].style.width) + 2 + "px";
                this.vs[this.av].accordionObj.style.height = parseInt(this.vs[this.av].dhxcont.mainCont[this.av].style.height) + 2 + "px";
            }
            ;
            this.vs[this.av].accordion.setSizes();
        }
        ;
        if (this.vs[this.av].dockedCell) {
            this.vs[this.av].dockedCell.updateNestedObjects();
        }
        ;
        if (this.vs[this.av].form)this.vs[this.av].form.setSizes();
    };
    this.obj.attachStatusBar = function () {
        if (this.vs[this.av].sb)return;
        var sbObj = document.createElement("DIV");
        if (this._isCell) {
            sbObj.className = "dhxcont_sb_container_layoutcell";
        } else {
            sbObj.className = "dhxcont_sb_container";
        }
        ;
        sbObj.id = "sbobj_" + this._genStr(12);
        sbObj.innerHTML = "<div class='dhxcont_statusbar'></div>";
        if (this.cv == this.av)this.vs[this.av].dhxcont.insertBefore(sbObj, this.vs[this.av].dhxcont.childNodes[this.vs[this.av].dhxcont.childNodes.length - 1]); else that.st.appendChild(sbObj);
        sbObj.setText = function (text) {
            this.childNodes[0].innerHTML = text;
        };
        sbObj.getText = function () {
            return this.childNodes[0].innerHTML;
        };
        sbObj.onselectstart = function (e) {
            e = e || event;
            e.returnValue = false;
            return false;
        };
        this.vs[this.av].sb = sbObj;
        this.vs[this.av].sbHeight = (this.skin == "dhx_web" ? 41 : (this.skin == "dhx_skyblue" ? 23 : sbObj.offsetHeight));
        this.vs[this.av].sbId = sbObj.id;
        if (this._doOnAttachStatusBar)this._doOnAttachStatusBar("init");
        this.adjust();
        return this.vs[this._viewRestore()].sb;
    };
    this.obj.detachStatusBar = function () {
        if (!this.vs[this.av].sb)return;
        this.vs[this.av].sb.setText = null;
        this.vs[this.av].sb.getText = null;
        this.vs[this.av].sb.onselectstart = null;
        this.vs[this.av].sb.parentNode.removeChild(this.vs[this.av].sb);
        this.vs[this.av].sb = null;
        this.vs[this.av].sbHeight = null;
        this.vs[this.av].sbId = null;
        this._viewRestore();
        if (this._doOnAttachStatusBar)this._doOnAttachStatusBar("unload");
    };
    this.obj.attachMenu = function (skin) {
        if (this.vs[this.av].menu)return;
        var menuObj = document.createElement("DIV");
        menuObj.style.position = "relative";
        menuObj.style.overflow = "hidden";
        menuObj.id = "dhxmenu_" + this._genStr(12);
        if (this.cv == this.av)this.vs[this.av].dhxcont.insertBefore(menuObj, this.vs[this.av].dhxcont.childNodes[0]); else that.st.appendChild(menuObj);
        this.vs[this.av].menu = new dhtmlXMenuObject(menuObj.id, (skin || this.skin));
        this.vs[this.av].menuHeight = (this.skin == "dhx_web" ? 29 : menuObj.offsetHeight);
        this.vs[this.av].menuId = menuObj.id;
        if (this._doOnAttachMenu)this._doOnAttachMenu("init");
        this.adjust();
        return this.vs[this._viewRestore()].menu;
    };
    this.obj.detachMenu = function () {
        if (!this.vs[this.av].menu)return;
        var menuObj = document.getElementById(this.vs[this.av].menuId);
        this.vs[this.av].menu.unload();
        this.vs[this.av].menu = null;
        this.vs[this.av].menuId = null;
        this.vs[this.av].menuHeight = null;
        menuObj.parentNode.removeChild(menuObj);
        menuObj = null;
        this._viewRestore();
        if (this._doOnAttachMenu)this._doOnAttachMenu("unload");
    };
    this.obj.attachToolbar = function (skin) {
        if (this.vs[this.av].toolbar)return;
        var toolbarObj = document.createElement("DIV");
        toolbarObj.style.position = "relative";
        toolbarObj.style.overflow = "hidden";
        toolbarObj.id = "dhxtoolbar_" + this._genStr(12);
        if (this.cv == this.av)this.vs[this.av].dhxcont.insertBefore(toolbarObj, this.vs[this.av].dhxcont.childNodes[(this.vs[this.av].menu != null ? 1 : 0)]); else that.st.appendChild(toolbarObj);
        this.vs[this.av].toolbar = new dhtmlXToolbarObject(toolbarObj.id, (skin || this.skin));
        this.vs[this.av].toolbarHeight = (this.skin == "dhx_web" ? 41 : toolbarObj.offsetHeight + (this._isLayout && this.skin == "dhx_skyblue" ? 2 : 0));
        this.vs[this.av].toolbarId = toolbarObj.id;
        if (this._doOnAttachToolbar)this._doOnAttachToolbar("init");
        this.adjust();
        return this.vs[this._viewRestore()].toolbar;
    };
    this.obj.detachToolbar = function () {
        if (!this.vs[this.av].toolbar)return;
        var toolbarObj = document.getElementById(this.vs[this.av].toolbarId);
        this.vs[this.av].toolbar.unload();
        this.vs[this.av].toolbar = null;
        this.vs[this.av].toolbarId = null;
        this.vs[this.av].toolbarHeight = null;
        toolbarObj.parentNode.removeChild(toolbarObj);
        toolbarObj = null;
        this._viewRestore();
        if (this._doOnAttachToolbar)this._doOnAttachToolbar("unload");
    };
    this.obj.attachGrid = function () {
        if (this._isWindow && this.skin == "dhx_skyblue") {
            this.vs[this.av].dhxcont.mainCont[this.av].style.border = "#a4bed4 1px solid";
            this._redraw();
        }
        ;
        var obj = document.createElement("DIV");
        obj.id = "dhxGridObj_" + this._genStr(12);
        obj.style.width = "100%";
        obj.style.height = "100%";
        obj.cmp = "grid";
        document.body.appendChild(obj);
        this.attachObject(obj.id, false, true);
        this.vs[this.av].grid = new dhtmlXGridObject(obj.id);
        this.vs[this.av].grid.setSkin(this.skin);
        if (this.skin != "dhx_web") {
            this.vs[this.av].grid.entBox.style.border = "0px solid white";
            this.vs[this.av].grid._sizeFix = 0;
        }
        ;
        this.vs[this.av].gridId = obj.id;
        this.vs[this.av].gridObj = obj;
        return this.vs[this._viewRestore()].grid;
    };
    this.obj.attachScheduler = function (day, mode) {
        var obj = document.createElement("DIV");
        obj.id = "dhxSchedObj_" + this._genStr(12);
        obj.innerHTML = '<div id="' + obj.id + '" class="dhx_cal_container" style="width:100%;height:100%;"><div class="dhx_cal_navline"><div class="dhx_cal_prev_button">&nbsp;</div><div class="dhx_cal_next_button">&nbsp;</div><div class="dhx_cal_today_button"></div><div class="dhx_cal_date"></div><div class="dhx_cal_tab" name="day_tab" style="right:204px;"></div><div class="dhx_cal_tab" name="week_tab" style="right:140px;"></div><div class="dhx_cal_tab" name="month_tab" style="right:76px;"></div></div><div class="dhx_cal_header"></div><div class="dhx_cal_data"></div></div>';
        document.body.appendChild(obj.firstChild);
        this.attachObject(obj.id, false, true);
        this.vs[this.av].sched = scheduler;
        this.vs[this.av].schedId = obj.id;
        scheduler.setSizes = scheduler.update_view;
        scheduler.destructor = function () {
        };
        scheduler.init(obj.id, day, mode);
        return this.vs[this._viewRestore()].sched;
    };
    this.obj.attachTree = function (rootId) {
        if (this._isWindow && this.skin == "dhx_skyblue") {
            this.vs[this.av].dhxcont.mainCont[this.av].style.border = "#a4bed4 1px solid";
            this._redraw();
        }
        ;
        var obj = document.createElement("DIV");
        obj.id = "dhxTreeObj_" + this._genStr(12);
        obj.style.width = "100%";
        obj.style.height = "100%";
        obj.cmp = "tree";
        document.body.appendChild(obj);
        this.attachObject(obj.id, false, true);
        this.vs[this.av].tree = new dhtmlXTreeObject(obj.id, "100%", "100%", (rootId || 0));
        this.vs[this.av].tree.setSkin(this.skin);
        this.vs[this.av].tree.allTree.childNodes[0].style.marginTop = "2px";
        this.vs[this.av].tree.allTree.childNodes[0].style.marginBottom = "2px";
        this.vs[this.av].treeId = obj.id;
        this.vs[this.av].treeObj = obj;
        return this.vs[this._viewRestore()].tree;
    };
    this.obj.attachTabbar = function (mode) {
        if (this._isWindow && this.skin == "dhx_skyblue") {
            this.vs[this.av].dhxcont.style.border = "none";
            this.setDimension(this.w, this.h);
        }
        ;
        var obj = document.createElement("DIV");
        obj.id = "dhxTabbarObj_" + this._genStr(12);
        obj.style.width = "100%";
        obj.style.height = "100%";
        obj.style.overflow = "hidden";
        obj.cmp = "tabbar";
        document.body.appendChild(obj);
        this.attachObject(obj.id, false, true);
        if (this.className == "dhtmlxLayoutSinglePoly")this.hideHeader();
        this.vs[this.av].tabbar = new dhtmlXTabBar(obj.id, mode || "top", 20);
        if (!this._isWindow)this.vs[this.av].tabbar._s.expand = true;
        this.vs[this.av].tabbar.setSkin(this.skin);
        this.vs[this.av].tabbar.adjustOuterSize();
        this.vs[this.av].tabbarId = obj.id;
        this.vs[this.av].tabbarObj = obj;
        return this.vs[this._viewRestore()].tabbar;
    };
    this.obj.attachFolders = function () {
        if (this._isWindow && this.skin == "dhx_skyblue") {
            this.vs[this.av].dhxcont.mainCont[this.av].style.border = "#a4bed4 1px solid";
            this._redraw();
        }
        ;
        var obj = document.createElement("DIV");
        obj.id = "dhxFoldersObj_" + this._genStr(12);
        obj.style.width = "100%";
        obj.style.height = "100%";
        obj.style.overflow = "hidden";
        obj.cmp = "folders";
        document.body.appendChild(obj);
        this.attachObject(obj.id, false, true);
        this.vs[this.av].folders = new dhtmlxFolders(obj.id);
        this.vs[this.av].folders.setSizes();
        this.vs[this.av].foldersId = obj.id;
        this.vs[this.av].foldersObj = obj;
        return this.vs[this._viewRestore()].folders;
    };
    this.obj.attachAccordion = function () {
        if (this._isWindow && this.skin == "dhx_skyblue") {
            this.vs[this.av].dhxcont.mainCont[this.av].style.border = "#a4bed4 1px solid";
            this._redraw();
        }
        ;
        var obj = document.createElement("DIV");
        obj.id = "dhxAccordionObj_" + this._genStr(12);
        if (this.skin == "dhx_web") {
            obj.style.left = "0px";
            obj.style.top = "0px";
            obj.style.width = parseInt(this.vs[this.av].dhxcont.mainCont[this.av].style.width) + "px";
            obj.style.height = parseInt(this.vs[this.av].dhxcont.mainCont[this.av].style.height) + "px";
        } else {
            obj.style.left = "-1px";
            obj.style.top = "-1px";
            obj.style.width = parseInt(this.vs[this.av].dhxcont.mainCont[this.av].style.width) + 2 + "px";
            obj.style.height = parseInt(this.vs[this.av].dhxcont.mainCont[this.av].style.height) + 2 + "px";
        }
        ;
        obj.style.position = "relative";
        obj.cmp = "accordion";
        document.body.appendChild(obj);
        this.attachObject(obj.id, false, true);
        this.vs[this.av].accordion = new dhtmlXAccordion(obj.id, this.skin);
        this.vs[this.av].accordion.setSizes();
        this.vs[this.av].accordionId = obj.id;
        this.vs[this.av].accordionObj = obj;
        return this.vs[this._viewRestore()].accordion;
    };
    this.obj.attachLayout = function (view, skin) {
        if (this._isCell && this.skin == "dhx_skyblue") {
            this.hideHeader();
            this.vs[this.av].dhxcont.style.border = "0px solid white";
            this.adjustContent(this.childNodes[0], 0);
        }
        ;
        if (this._isCell && this.skin == "dhx_web") {
            this.hideHeader();
        }
        ;
        var obj = document.createElement("DIV");
        obj.id = "dhxLayoutObj_" + this._genStr(12);
        obj.style.overflow = "hidden";
        obj.style.position = "absolute";
        obj.style.left = "0px";
        obj.style.top = "0px";
        obj.style.width = parseInt(this.vs[this.av].dhxcont.mainCont[this.av].style.width) + "px";
        obj.style.height = parseInt(this.vs[this.av].dhxcont.mainCont[this.av].style.height) + "px";
        if (this._isAcc && this.skin == "dhx_skyblue") {
            obj.style.left = "-1px";
            obj.style.top = "-1px";
            obj.style.width = parseInt(this.vs[this.av].dhxcont.mainCont[this.av].style.width) + 2 + "px";
            obj.style.height = parseInt(this.vs[this.av].dhxcont.mainCont[this.av].style.height) + 2 + "px";
        }
        ;
        obj.dhxContExists = true;
        obj.cmp = "layout";
        document.body.appendChild(obj);
        this.attachObject(obj.id, false, true);
        this.vs[this.av].layout = new dhtmlXLayoutObject(obj, view, (skin || this.skin));
        if (this._isWindow)this.attachEvent("_onBeforeTryResize", this.vs[this.av].layout._defineWindowMinDimension);
        this.vs[this.av].layoutId = obj.id;
        this.vs[this.av].layoutObj = obj;
        return this.vs[this._viewRestore()].layout;
    };
    this.obj.attachEditor = function (skin) {
        if (this._isWindow && this.skin == "dhx_skyblue") {
            this.vs[this.av].dhxcont.mainCont[this.av].style.border = "#a4bed4 1px solid";
            this._redraw();
        }
        ;
        var obj = document.createElement("DIV");
        obj.id = "dhxEditorObj_" + this._genStr(12);
        obj.style.position = "relative";
        obj.style.display = "none";
        obj.style.overflow = "hidden";
        obj.style.width = "100%";
        obj.style.height = "100%";
        obj.cmp = "editor";
        document.body.appendChild(obj);
        this.attachObject(obj.id, false, true);
        this.vs[this.av].editor = new dhtmlXEditor(obj.id, this.skin);
        this.vs[this.av].editorId = obj.id;
        this.vs[this.av].editorObj = obj;
        return this.vs[this._viewRestore()].editor;
    };
    this.obj.attachMap = function (opts) {
        var obj = document.createElement("DIV");
        obj.id = "GMapsObj_" + this._genStr(12);
        obj.style.position = "relative";
        obj.style.display = "none";
        obj.style.overflow = "hidden";
        obj.style.width = "100%";
        obj.style.height = "100%";
        obj.cmp = "gmaps";
        document.body.appendChild(obj);
        this.attachObject(obj.id, false, true);
        if (!opts)opts = {center: new google.maps.LatLng(40.719837, -73.992348), zoom: 11, mapTypeId: google.maps.MapTypeId.ROADMAP};
        this.vs[this.av].gmaps = new google.maps.Map(obj, opts);
        return this.vs[this.av].gmaps;
    };
    this.obj.attachObject = function (obj, autoSize, localCall) {
        if (typeof(obj) == "string") obj = document.getElementById(obj);
        if (autoSize) {
            obj.style.visibility = "hidden";
            obj.style.display = "";
            var objW = obj.offsetWidth;
            var objH = obj.offsetHeight;
        }
        ;
        this._attachContent("obj", obj);
        if (autoSize && this._isWindow) {
            obj.style.visibility = "visible";
            this._adjustToContent(objW, objH);
        }
        ;
        if (!localCall)this._viewRestore();
    };
    this.obj.detachObject = function (remove, moveTo) {
        var p = null;
        var pObj = null;
        var t = ["tree", "grid", "layout", "tabbar", "accordion", "folders"];
        for (var q = 0; q < t.length; q++) {
            if (this.vs[this.av][t[q]]) {
                p = this.vs[this.av][t[q]];
                pObj = this.vs[this.av][t[q] + "Obj"];
                if (remove) {
                    if (p.unload)p.unload();
                    if (p.destructor)p.destructor();
                    while (pObj.childNodes.length > 0)pObj.removeChild(pObj.childNodes[0]);
                    pObj.parentNode.removeChild(pObj);
                    pObj = null;
                    p = null;
                } else {
                    document.body.appendChild(pObj);
                    pObj.style.display = "none";
                }
                ;
                this.vs[this.av][t[q]] = null;
                this.vs[this.av][t[q] + "Id"] = null;
                this.vs[this.av][t[q] + "Obj"] = null;
            }
        }
        ;
        if (p != null && pObj != null)return new Array(p, pObj);
        if (remove && this.vs[this.av]._frame) {
            this._detachURLEvents();
            this.vs[this.av]._frame = null;
        }
        ;
        var objA = this.vs[this.av].dhxcont.mainCont[this.av];
        while (objA.childNodes.length > 0) {
            if (remove == true) {
                objA.removeChild(objA.childNodes[0]);
            } else {
                var obj = objA.childNodes[0];
                if (moveTo != null) {
                    if (typeof(moveTo) != "object") moveTo = document.getElementById(moveTo);
                    moveTo.appendChild(obj);
                } else {
                    document.body.appendChild(obj);
                }
                ;
                obj.style.display = "none";
            }
        }
    };
    this.obj.appendObject = function (obj) {
        if (typeof(obj) == "string") {
            obj = document.getElementById(obj);
        }
        ;
        this._attachContent("obj", obj, true);
    };
    this.obj.attachHTMLString = function (str) {
        this._attachContent("str", str);
        var z = str.match(/<script[^>]*>[^\f]*?<\/script>/g) || [];
        for (var i = 0; i < z.length; i++) {
            var s = z[i].replace(/<([\/]{0,1})script[^>]*>/g, "")
            if (window.execScript)window.execScript(s); else window.eval(s);
        }
    };
    this.obj.attachURL = function (url, ajax) {
        this._attachContent((ajax == true ? "urlajax" : "url"), url, false);
        this._viewRestore();
    };
    this.obj.adjust = function () {
        if (this.skin == "dhx_skyblue") {
            if (this.vs[this.av].menu) {
                if (this._isWindow || this._isLayout) {
                    this.vs[this.av].menu._topLevelOffsetLeft = 0;
                    document.getElementById(this.vs[this.av].menuId).style.height = "26px";
                    this.vs[this.av].menuHeight = document.getElementById(this.vs[this.av].menuId).offsetHeight;
                    if (this._doOnAttachMenu)this._doOnAttachMenu("show");
                }
                ;
                if (this._isCell) {
                    document.getElementById(this.vs[this.av].menuId).className += " in_layoutcell";
                    this.vs[this.av].menuHeight = 25;
                }
                ;
                if (this._isAcc) {
                    document.getElementById(this.vs[this.av].menuId).className += " in_acccell";
                    this.vs[this.av].menuHeight = 25;
                }
                ;
                if (this._doOnAttachMenu)this._doOnAttachMenu("adjust");
            }
            ;
            if (this.vs[this.av].toolbar) {
                if (this._isWindow || this._isLayout) {
                    document.getElementById(this.vs[this.av].toolbarId).style.height = "29px";
                    this.vs[this.av].toolbarHeight = document.getElementById(this.vs[this.av].toolbarId).offsetHeight;
                    if (this._doOnAttachToolbar)this._doOnAttachToolbar("show");
                }
                ;
                if (this._isCell) {
                    document.getElementById(this.vs[this.av].toolbarId).className += " in_layoutcell";
                }
                ;
                if (this._isAcc) {
                    document.getElementById(this.vs[this.av].toolbarId).className += " in_acccell";
                }
            }
        }
        ;
        if (this.skin == "dhx_web") {
        }
    };
    this.obj._attachContent = function (type, obj, append) {
        if (append !== true) {
            if (this.vs[this.av]._frame) {
                this._detachURLEvents();
                this.vs[this.av]._frame = null;
            }
            ;
            while (this.vs[this.av].dhxcont.mainCont[this.av].childNodes.length > 0)this.vs[this.av].dhxcont.mainCont[this.av].removeChild(this.vs[this.av].dhxcont.mainCont[this.av].childNodes[0]);
        }
        ;
        if (type == "url") {
            if (this._isWindow && obj.cmp == null && this.skin == "dhx_skyblue") {
                this.vs[this.av].dhxcont.mainCont[this.av].style.border = "#a4bed4 1px solid";
                this._redraw();
            }
            ;
            var fr = document.createElement("IFRAME");
            fr.frameBorder = 0;
            fr.border = 0;
            fr.style.width = "100%";
            fr.style.height = "100%";
            fr.setAttribute("src", "javascript:false;");
            this.vs[this.av].dhxcont.mainCont[this.av].appendChild(fr);
            fr.src = obj;
            this.vs[this.av]._frame = fr;
            this._attachURLEvents();
        } else if (type == "urlajax") {
            if (this._isWindow && obj.cmp == null && this.skin == "dhx_skyblue") {
                this.vs[this.av].dhxcont.mainCont[this.av].style.border = "#a4bed4 1px solid";
                this.vs[this.av].dhxcont.mainCont[this.av].style.backgroundColor = "#FFFFFF";
                this._redraw();
            }
            ;
            var t = this;
            var xmlParser = function () {
                t.attachHTMLString(this.xmlDoc.responseText, this);
                if (t._doOnFrameContentLoaded)t._doOnFrameContentLoaded();
                this.destructor();
            };
            var xmlLoader = new dtmlXMLLoaderObject(xmlParser, window);
            xmlLoader.dhxWindowObject = this;
            xmlLoader.loadXML(obj);
        } else if (type == "obj") {
            if (this._isWindow && obj.cmp == null && this.skin == "dhx_skyblue") {
                this.vs[this.av].dhxcont.mainCont[this.av].style.border = "#a4bed4 1px solid";
                this.vs[this.av].dhxcont.mainCont[this.av].style.backgroundColor = "#FFFFFF";
                this._redraw();
            }
            ;
            this.vs[this.av].dhxcont._frame = null;
            this.vs[this.av].dhxcont.mainCont[this.av].appendChild(obj);
            this.vs[this.av].dhxcont.mainCont[this.av].style.overflow = (append === true ? "auto" : "hidden");
            obj.style.display = "";
        } else if (type == "str") {
            if (this._isWindow && obj.cmp == null && this.skin == "dhx_skyblue") {
                this.vs[this.av].dhxcont.mainCont[this.av].style.border = "#a4bed4 1px solid";
                this.vs[this.av].dhxcont.mainCont[this.av].style.backgroundColor = "#FFFFFF";
                this._redraw();
            }
            ;
            this.vs[this.av].dhxcont._frame = null;
            this.vs[this.av].dhxcont.mainCont[this.av].innerHTML = obj;
        }
    };
    this.obj._attachURLEvents = function () {
        var t = this;
        var fr = this.vs[this.av]._frame;
        if (_isIE) {
            fr.onreadystatechange = function (a) {
                if (fr.readyState == "complete") {
                    try {
                        fr.contentWindow.document.body.onmousedown = function () {
                            if (t._doOnFrameMouseDown)t._doOnFrameMouseDown();
                        }
                    } catch (e) {
                    }
                    ;
                    try {
                        if (t._doOnFrameContentLoaded)t._doOnFrameContentLoaded();
                    } catch (e) {
                    }
                }
            }
        } else {
            fr.onload = function () {
                try {
                    fr.contentWindow.onmousedown = function () {
                        if (t._doOnFrameMouseDown)t._doOnFrameMouseDown();
                    }
                } catch (e) {
                }
                ;
                try {
                    if (t._doOnFrameContentLoaded)t._doOnFrameContentLoaded();
                } catch (e) {
                }
            }
        }
    };
    this.obj._detachURLEvents = function () {
        if (_isIE) {
            try {
                this.vs[this.av]._frame.onreadystatechange = null;
                this.vs[this.av]._frame.contentWindow.document.body.onmousedown = null;
                this.vs[this.av]._frame.onload = null;
            } catch (e) {
            }
        } else {
            try {
                this.vs[this.av]._frame.contentWindow.onmousedown = null;
                this.vs[this.av]._frame.onload = null;
            } catch (e) {
            }
        }
    };
    this.obj.showMenu = function () {
        if (!(this.vs[this.av].menu && this.vs[this.av].menuId)) return;
        if (document.getElementById(this.vs[this.av].menuId).style.display != "none") return;
        this.vs[this.av].menuHidden = false;
        if (this._doOnAttachMenu)this._doOnAttachMenu("show");
        document.getElementById(this.vs[this.av].menuId).style.display = "";
        this._viewRestore();
    };
    this.obj.hideMenu = function () {
        if (!(this.vs[this.av].menu && this.vs[this.av].menuId)) return;
        if (document.getElementById(this.vs[this.av].menuId).style.display == "none") return;
        document.getElementById(this.vs[this.av].menuId).style.display = "none";
        this.vs[this.av].menuHidden = true;
        if (this._doOnAttachMenu)this._doOnAttachMenu("hide");
        this._viewRestore();
    };
    this.obj.showToolbar = function () {
        if (!(this.vs[this.av].toolbar && this.vs[this.av].toolbarId)) return;
        if (document.getElementById(this.vs[this.av].toolbarId).style.display != "none") return;
        this.vs[this.av].toolbarHidden = false;
        if (this._doOnAttachToolbar)this._doOnAttachToolbar("show");
        document.getElementById(this.vs[this.av].toolbarId).style.display = "";
        this._viewRestore();
    };
    this.obj.hideToolbar = function () {
        if (!(this.vs[this.av].toolbar && this.vs[this.av].toolbarId)) return;
        if (document.getElementById(this.vs[this.av].toolbarId).style.display == "none") return;
        this.vs[this.av].toolbarHidden = true;
        document.getElementById(this.vs[this.av].toolbarId).style.display = "none";
        if (this._doOnAttachToolbar)this._doOnAttachToolbar("hide");
        this._viewRestore();
    };
    this.obj.showStatusBar = function () {
        if (!(this.vs[this.av].sb && this.vs[this.av].sbId)) return;
        if (document.getElementById(this.vs[this.av].sbId).style.display != "none") return;
        this.vs[this.av].sbHidden = false;
        if (this._doOnAttachStatusBar)this._doOnAttachStatusBar("show");
        document.getElementById(this.vs[this.av].sbId).style.display = "";
        this._viewRestore();
    };
    this.obj.hideStatusBar = function () {
        if (!(this.vs[this.av].sb && this.vs[this.av].sbId)) return;
        if (document.getElementById(this.vs[this.av].sbId).style.display == "none") return;
        this.vs[this.av].sbHidden = true;
        document.getElementById(this.vs[this.av].sbId).style.display = "none";
        if (this._doOnAttachStatusBar)this._doOnAttachStatusBar("hide");
        this._viewRestore();
    };
    this.obj._dhxContDestruct = function () {
        var av = this.av;
        for (var a in this.vs) {
            this.av = a;
            this.detachMenu();
            this.detachToolbar();
            this.detachStatusBar();
            this.detachObject(true);
            this.vs[a].dhxcont.mainCont[a].parentNode.removeChild(this.vs[a].dhxcont.mainCont[a]);
            this.vs[a].dhxcont.mainCont[a] = null;
        }
        ;
        this.vs[this.dv].dhxcont.mainCont = null;
        this.vs[this.dv].dhxcont.parentNode.removeChild(this.vs[this.dv].dhxcont);
        for (var a in this.vs)this.vs[a].dhxcont = null;
        this.vs = null;
        this.attachMenu = null;
        this.attachToolbar = null;
        this.attachStatusBar = null;
        this.detachMenu = null;
        this.detachToolbar = null;
        this.detachStatusBar = null;
        this.showMenu = null;
        this.showToolbar = null;
        this.showStatusBar = null;
        this.hideMenu = null;
        this.hideToolbar = null;
        this.hideStatusBar = null;
        this.attachGrid = null;
        this.attachScheduler = null;
        this.attachTree = null;
        this.attachTabbar = null;
        this.attachFolders = null;
        this.attachAccordion = null;
        this.attachLayout = null;
        this.attachEditor = null;
        this.attachObject = null;
        this.detachObject = null;
        this.appendObject = null;
        this.attachHTMLString = null;
        this.attachURL = null;
        this.view = null;
        this.show = null;
        this.adjust = null;
        this.setMinContentSize = null;
        this.moveContentTo = null;
        this.adjustContent = null;
        this.coverBlocker = null;
        this.showCoverBlocker = null;
        this.hideCoverBlocker = null;
        this.updateNestedObjects = null;
        this._attachContent = null;
        this._attachURLEvents = null;
        this._detachURLEvents = null;
        this._viewRestore = null;
        this._setPadding = null;
        this._init = null;
        this._genStr = null;
        this._dhxContDestruct = null;
        that.st.parentNode.removeChild(that.st);
        that.st = null;
        that.setContent = null;
        that.dhxcont = null;
        that.obj = null;
        that = null;
        if (dhtmlx.detaches)for (var a in dhtmlx.detaches)dhtmlx.detaches[a](this);
    };
    if (dhtmlx.attaches)for (var a in dhtmlx.attaches)this.obj[a] = dhtmlx.attaches[a];
};
dhtmlx.skin = 'dhx_skyblue';