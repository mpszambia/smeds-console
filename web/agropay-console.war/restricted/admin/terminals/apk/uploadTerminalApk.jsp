<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Feb 27, 2013
  Time: 10:55:44 AM
  To change this template use File | Settings | File Templates.
 --%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="util" uri="mps-util" %>

<util:noCache/>
<html>
<head>
    <title>File Upload</title>
    <link rel="stylesheet" type="text/css" href="<c:url value="/css/applicationStyle.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout_full.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlx.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/layout/codebase/skins/dhtmlxlayout_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/windows/codebase/skins/dhtmlxwindows_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlxTabbar/codebase/dhtmlxtabbar.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlxVault_std_1.6/codebase/dhtmlxvault.css"/>">

    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout_full.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>

    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlxTabbar/codebase/dhtmlxtabbar.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlxTabbar/codebase/dhtmlxtabbar_start.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlxVault_std_1.6/codebase/dhtmlxvault.js"/>"></script>


    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/scripts.js"/>"></script>
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/Alerts.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/submission.js"/>"></script>

    <script type="text/javascript">

        var attempts = 0;
        var timeout = 30000;    // In milliseconds
        var max_attempts = 5;  // Six from 0
        var script_url = ''    // The location of the target processing script
        var junk = '';         // The variables we're POSTing, probably set in trigger()
        var t = '';

        // Cross-Browser XMLHttpRequest()
        function createXHR() {
            try {
                return new XMLHttpRequest();
            } catch (e) {
            }
            try {
                return new ActiveXObject("Msxml2.XMLHTTP.7.0");
            } catch (e) {
            }
            try {
                return new ActiveXObject("Msxml2.XMLHTTP.6.0");
            } catch (e) {
            }
            try {
                return new ActiveXObject("Msxml2.XMLHTTP.5.0");
            } catch (e) {
            }
            try {
                return new ActiveXObject("Msxml2.XMLHTTP.4.0");
            } catch (e) {
            }
            try {
                return new ActiveXObject("Msxml2.XMLHTTP.3.0");
            } catch (e) {
            }
            try {
                return new ActiveXObject("Msxml2.XMLHTTP");
            } catch (e) {
            }
            try {
                return new ActiveXObject("Microsoft.XMLHTTP");
            } catch (e) {
            }
            alert("Please enable ActiveX or update your browser.");
            return null;
        }

        // User calls this function, i.e. onclick event handler
        function trigger() {
            // Re-set the time-out in case the user interrupts the cycle
            clearTimeout(t);
            attempts = 0;
            timeout = 30000;

            driver();
        }

        // Handle the state changes of the XHR
        function callback() {
            if (xmlhttp.readyState == 4 && xmlhttp.status == 200) {
                // Success! Re-set the time-out for the next round.
                clearTimeout(t);
                attempts = 0;
                timeout = 10000;

                xmlhttp = '';

                // Perform whatever action we need to do on success.
                moduleProgressOff();
            }
            else {
                // Error handling/Request status indication
            }
            alert('It is me again');
        }

        // The guts of the request
        function driver() {
            moduleProgressOn();

            closeWindow();

            xmlhttp = createXHR();

            xmlhttp.open("POST", script_url, true);

            t = setTimeout(function () {
                timedOut();
            }, timeout);
            xmlhttp.onreadystatechange = function () {
                callback();
            }

            xmlhttp.setRequestHeader("Content-type", "application/x-www-form-urlencoded");
            xmlhttp.send(junk);
        }

        // Run this if we time out
        function timedOut() {
            if (typeof(xmlhttp) == 'object')
                xmlhttp.abort();

            if (attempts < max_attempts) {
                // We timed out. Back off the time-out a bit.
                attempts++;
                timeout = timeout + 200;
                // We're adding 200ms to the timeout each iteration, YMMV.
                // Maybe if attempts == max_attempts make the timeout really huge.

                // Play it again, Sam!
                driver();
            }
            else {
                // We failed. Set the timeout back to default for the next round.
                timeout = 30000;
                attempts = 0;
                xmlhttp = '';
                alert("Timed out while sending request to server.");
            }
        }

        var vault = null;

        function createVault() {
            var fileName;
            vault = new dhtmlXVaultObject();
            vault.setImagePath("<c:url value="/dhtmlx/dhtmlxVault_std_1.6/codebase/imgs"/>");  //codebase/imgs/
            vault.setServerHandlers("<c:url value="/dhtmlx/dhtmlxVault_std_1.6/handlers/jsp/UploadHandler.jsp"/>", "<c:url value="/dhtmlx/dhtmlxVault_std_1.6/handlers/jsp/GetInfoHandler.jsp"/>", "<c:url value="/dhtmlx/dhtmlxVault_std_1.6/handlers/jsp/GetIdHandler.jsp"/>");
            vault.onUploadComplete = function (files) {
                var s = "";
                for (var i = 0; i < files.length; i++) {
                    var file = files[i];
                    s += ("id:" + file.id + ",name:" + file.name + ",uploaded:" + file.uploaded + ",error:" + file.error) + "\n";

                    if (file.uploaded && !file.error) {
                        fileName = file.name;
                        initializeFileUpload(fileName);
                        <%--script_url = "<c:url value="actionLoadLuSEDepositFile.jsp"/>?fileName=" + fileName;--%>

//                     trigger();
                    }
                }

            };

            vault.create("vault");
        }

        function initializeFileUpload(fileName) {

            if (fileName != null && fileName != "") {
                //moduleProgressOn();
                var url = "<c:url value="actionLoadApkFile.jsp"/>?fileName=" + fileName;
                var ajaxRequest = GetBrowserXMLHttpRequest();
                // Create a function that will receive data sent from the server
                ajaxRequest.onreadystatechange = function () {
                    if (ajaxRequest.readyState == 4) {
                        var response = ajaxRequest.responseText;
                        response = response.trimAll();
                        alert(response);
                        var resultList = response.split('|');
                        if (resultList.length > 1) {
                            var code = resultList[0];
                            var msg = resultList[1];
                            setStatusMessage(msg);

                        }
                        closeWindow();
                        //moduleProgressOff();
                    }
                };
                ajaxRequest.open("GET", url, true);
                ajaxRequest.send(null);
            }
        }

        function closeWindow() {
            //parent is sub_dividends.jsp
            parent.closeWindow();
        }

        function setStatusMessage(message) {
            //parent is sub_dividends.jsp
            parent.setStatusMessage(message);
        }

        function moduleProgressOn() {
            //parent is sub_dividends.jsp
            parent.moduleProgressOn();
        }

        function moduleProgressOff() {
            //parent is sub_dividends.jsp
            parent.moduleProgressOff();
        }
    </script>

</head>
<body onload="createVault();">
<div id="vault" style="width:100%;height:100%;">
</div>
</body>
</html>