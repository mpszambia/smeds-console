<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.security.views.Module" %>
<%@ page import="com.ads.agropay.persistence.views.enums.CommissionType" %>
<%@ page import="java.util.List" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<html>
<%
    List<Module> modules = ConsoleApplicationCore.getInstance().getServiceModulesResource().getAllModules().getPayload().getValues();
    session.setAttribute("modules",modules);
    pageContext.setAttribute("PERCENTAGE",CommissionType.PERCENTAGE);
    pageContext.setAttribute("FIXED",CommissionType.FIXED);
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

        var alertpath='<c:url value="/Dialogs/SystemDialog.jsp"/>';
        var checkOK = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789";
        var myLayout,inputPriceForm,toolbar, organizationsCombo,locationsCombo;



        function doOnLoad() {
            myLayout = new dhtmlXLayoutObject({
                parent: document.body,  // parent container
                pattern: "1C",           // layout's pattern
                skin: "dhx_skyblue"     // optional, layout's skin
            });

            myLayout.cells("a").hideHeader();
            toolbar = myLayout.cells("a").attachToolbar();
            setupToolBar(toolbar);

            inputPriceForm = myLayout.cells("a").attachForm();
            inputPriceForm.loadStruct('<c:url value="data/generatePriceSettingForm.jsp?inputId=${param.inputId}"/>',doOnPriceFormGenerated);
            inputPriceForm.setSkin("dhx_skyblue");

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



        function doOnUnload() {
            inputPriceForm.unload();
            inputPriceForm = null;
            parent.closePriceInputWindow();
        }

        function doOnPriceFormGenerated(){
            var inputPriceField = inputPriceForm.getItem("locationPrice");
            if(inputPriceField) {
                inputPriceField.focus();
            }
        }


        function setupToolBar(toolbar) {

            toolbar.setIconsPath("<c:url value="/images/icons/" />");
            toolbar.addButton('btnSave', 0, "Save", "save.png", null);
            toolbar.setItemToolTip('btnSave', 'Save user');
            toolbar.addSeparator("sep", 1);
            toolbar.addButton('btnCancel', 2, "Close", "button_cancel.gif", null);
            toolbar.setItemToolTip('btnCancel', 'Close');
            toolbar.attachEvent("onClick", onButtonClick);

            return true;
        }

        function saveLocationInput(){

            var inputPrice = inputPriceForm.getItemValue("locationPrice");
            var commissionType = inputPriceForm.getItemValue("commissionType");
            var commissionPercentage = inputPriceForm.getItemValue("commissionPercentage");
            var commissionFixed = inputPriceForm.getItemValue("commissionFixed");
            var commissionValue = '';
            if(commissionType==='${PERCENTAGE}'){
                commissionValue = commissionPercentage;
            }else if(commissionType==='${FIXED}'){
                commissionValue = commissionFixed;
            }



            var inputId = '${param.inputId}';
            var state = '${param.state}';
            var url = "<c:url value="../actions/actionUpdateContractLinks.jsp"/>?commissionValue="+commissionValue+"&commissionType="+commissionType+"&inputPrice="+inputPrice+"&inputId="+inputId+"&state="+state;
            var ajaxRequest = GetBrowserXMLHttpRequest();
            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function() {
                if (ajaxRequest.readyState === 4) {
                    var response = ajaxRequest.responseText;
                    response = response.trimAll();
                    var resultList = response.split('|');
                    if (resultList.length > 1) {
                        var code = resultList[0];
                        if (code === '0') {
                            //update successful, refresh grid
                            doOnUnload();
                        }else{
                            //not successful with update, notify user
                        }
                    }
                }
            };
            ajaxRequest.open("GET", url, true);
            ajaxRequest.send(null);
        }

        function onButtonClick(buttonId) {
            if (buttonId === 'btnSave') {
                saveLocationInput();
            }else if (buttonId === 'btnCancel') {
                doOnUnload();
            }
        }

    </script>
</head>
<body onload="doOnLoad();">
</body>
</html>