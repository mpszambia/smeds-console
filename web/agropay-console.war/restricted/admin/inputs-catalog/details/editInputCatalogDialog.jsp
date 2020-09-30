<%@ page import="com.ads.agropay.persistence.views.Input" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<html>
<%
    Input input = (Input) session.getAttribute(Input.class.getName());
    pageContext.setAttribute("input",input);
%>
<head>
    <link rel=stylesheet href="<c:url value="/dhtmlx_v51/dhtmlxSuite_v51_std/codebase/dhtmlx.css"/>" type="text/css">
    <link rel=stylesheet href="<c:url value="/dhtmlx_v51/dhtmlxSuite_v51_std/skins/material/dhtmlx.css"/>" type="text/css">
    <link rel=stylesheet href="<c:url value="/dhtmlx_v51/dhtmlxSuite_v51_std/skins/skyblue/dhtmlx.css"/>" type="text/css">
    <script language="javascript" src="<c:url value="/dhtmlx_v51/dhtmlxSuite_v51_std/codebase/dhtmlx.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/scripts.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/Alerts.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>
    <style>
        /* it's important to set width/height to 100% for full-screen init */
        html, body {
            width: 100%;
            height: 100%;
            margin: 0px;
            overflow: hidden;
        }
    </style>
    <script>

        var checkOK = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789";
        var formLayout,inputEditForm,toolbar;



        function doOnLoad() {

            formLayout = new dhtmlXLayoutObject({
                parent: document.body,  // parent container
                pattern: "1C",           // layout's pattern
                skin: "dhx_skyblue"     // optional, layout's skin
            });

            formLayout.cells("a").hideHeader();
            toolbar = formLayout.cells("a").attachToolbar();
            setupToolBar(toolbar);
            inputEditForm = formLayout.cells("a").attachForm();
            inputEditForm.setSkin("dhx_skyblue");
            inputEditForm.loadStruct('<c:url value="data/generateInputCatalogEditForm.jsp"/>',doOnEditFormGenerated);


        }

        function checkAlphaNum(checkStr) {
            var allValid = true;
            var ch;
            for (i = 0;  i < checkStr.length;  i++) {
                ch = checkStr.charAt(i);
                for (j = 0;  j < checkOK.length;  j++)
                    if (ch === checkOK.charAt(j))
                        break;
                if (j === checkOK.length) {
                    allValid = false;
                    break;
                }
            }
            return allValid;
        }



        function doOnUnload(reload) {
            inputEditForm.unload();
            inputEditForm = null;
            parent.closeEditWindow(reload);
        }

        function doOnEditFormGenerated(){
            inputEditForm.setItemValue("product_photo", "avatar.jpg");
        }


        function setupToolBar(toolbar) {

            toolbar.setIconsPath("<c:url value="/images/icons/" />");
            toolbar.addButton('btnSave', 0, "Save", "save.png", null);
            toolbar.setItemToolTip('btnSave', 'Save input');
            toolbar.addSeparator("sep", 1);
            toolbar.addButton('btnCancel', 2, "Close", "button_cancel.gif", null);
            toolbar.setItemToolTip('btnCancel', 'Close');
            toolbar.attachEvent("onClick", onButtonClick);

            return true;
        }

        function onButtonClick(buttonId) {
            if (buttonId === 'btnSave') {
                saveInput();
            }else if (buttonId === 'btnCancel') {
                doOnUnload(false);
            }
        }

        function saveInput(){

            parent.moduleProgressOn();
            var price = inputEditForm.getItemValue("price");

            var url = "<c:url value="../actions/actionRegisterInputInCatalog.jsp"/>?create=false&catalogPrice="+price;
            var ajaxRequest = GetBrowserXMLHttpRequest();
            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function() {
                if (ajaxRequest.readyState === 4) {
                    var response = ajaxRequest.responseText;
                    response = response.trim();
                    var resultList = response.split('|');
                    if (resultList.length > 1) {
                        var code = resultList[0];
                        if (code === '0') {
                            //update successful, refresh grid
                        }else{
                            //not successful with update, notify user
                            alert(resultList[1]);
                        }
                        parent.moduleProgressOff();
                        doOnUnload(true);
                    }
                }
            };
            ajaxRequest.open("GET", url, true);
            ajaxRequest.send(null);
        }

    </script>
</head>
<body onload="doOnLoad();">
</body>
</html>