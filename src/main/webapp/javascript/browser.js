var NS4 = (navigator.appName.indexOf("Netscape") >= 0 && !document.getElementById) ? true : false;
var IE4 = (document.all && !document.getElementById) ? true : false;
var IE5 = (document.getElementById && document.all) ? true : false;
var NS6 = (document.getElementById && navigator.appName.indexOf("Netscape") >= 0) ? true : false;
var W3C = (document.getElementById) ? true : false;
