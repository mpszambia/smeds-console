<%@ page import="java.util.Date" %>
<%--
 Created by IntelliJ IDEA.
 User: david.mulenga
 Date: Oct 1, 2012
 Time: 5:10:13 PM
 To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="util" uri="mps-util" %>

<util:noCache/>

<c:set var="dateFormat" value="yyyy-MM-dd"/>
<c:set var="today" value="<%= new Date() %>"/>

<html>
<head>
    <title></title>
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

    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout_full.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>

    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlxTabbar/codebase/dhtmlxtabbar.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlxTabbar/codebase/dhtmlxtabbar_start.js"/>"></script>

    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/scripts.js"/>"></script>
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/Alerts.js"/>"></script>
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/popcalendar.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>

    <script type="text/javascript">

        var alertpath = '<c:url value="/Dialogs/SystemDialog.jsp"/>';

        var bgWarningColor = 'yellow';
        var bgOkayColor = '';
        var bgSuccessColor = 'green';
        var bgErrorColor = 'red';

        function setupToolBar(toolbar) {

            toolbar.setIconsPath("<c:url value="/images/icons/" />");

            toolbar.addButton('btnSave', 0, "Save", "document_ok.gif", "document_ok.gif");
            toolbar.setItemToolTip('btnSave', 'Save district');
            toolbar.addSeparator("sep", 1);
            toolbar.addButton('btnClose', 2, "Close", "button_close.gif", "button_cancel.gif");
            toolbar.setItemToolTip('btnClose', 'Close');

            toolbar.attachEvent("onClick", onButtonClick);

        }

        function onButtonClick(buttonId) {
            if (buttonId == 'btnSave') {
                saveDistrict();
            }
            else if (buttonId == 'btnClose') {
                noContext();
            }
        }

        function saveDistrict() {
            moduleProgressOn();

            toolbar.disableItem('btnSave');


            var txtStartDate = document.getElementById('startDate');
            var txtEndDate = document.getElementById('endDate');

            var startDate = txtStartDate.value;
            var endDate = txtEndDate.value;

            txtStartDate.style.background = bgOkayColor;
            txtEndDate.style.background = bgOkayColor;
            if (startDate == '' || endDate == '') {
                if (startDate == '') {
                    txtStartDate.style.background = bgWarningColor;
                }
                if (endDate == '') {
                    txtEndDate.style.background = bgWarningColor;
                }
                toolbar.enableItem('btnSave');
                moduleProgressOff();
            } else {

                var url = "<c:url value="actionSaveWorkPackage.jsp"/>?startDate=" + startDate + '&endDate=' + endDate;
                var ajaxRequest = GetBrowserXMLHttpRequest();

                // Create a function that will receive data sent from the server
                ajaxRequest.onreadystatechange = function() {
                    if (ajaxRequest.readyState == 4) {
                        var response = ajaxRequest.responseText;
                        response = response.trimAll();

                        var resultList = response.split('|');
                        if (resultList.length > 1) {
                            var code = resultList[0];
                            var msg = resultList[1];

                            var msgBoard = document.getElementById('messageBoard');
                            msgBoard.innerHTML = msg;

                            if (code == 0) {

                                msgBoard.style.color = bgSuccessColor;

                                workPackageGrid();

                            } else {
                                msgBoard.style.color = bgErrorColor;

                                toolbar.enableItem('btnSave');
                            }

                            moduleProgressOff();
                        }

                    }
                };
                ajaxRequest.open("GET", url, true);
                ajaxRequest.send(null);
            }

        }


        function workPackageGrid() {
            //parent is sub_invoicing.jsp
            parent.workPackageGrid();
        }

        function noContext() {
            //parent is sub_invoicing.jsp
            parent.loadNoContext();
        }

        function moduleProgressOn() {
            //parent is sub_invoicing.jsp
            parent.moduleProgressOn();
        }

        function moduleProgressOff() {
            //parent is sub_invoicing.jsp
            parent.moduleProgressOff();
        }

    </script>
</head>

<body bgcolor="#FFFFFF" text="#000000" leftmargin="0" topmargin="0" marginwidth="0"
      marginheight="0">
<form action="" method="post" name="form1" id="form1">
    <%--Setup toolbar container--%>
    <div id="toolBarObj"></div>
    <%-- End toolbar container--%>

    <table class="controlbox" width="100%">

        <tr valign="top">
            <td>
                <fieldset>
                    <legend>Work Package Details :</legend>

                    <table class="fieldbox" width="70%" cellspacing="4" id="editableForm">
                        <tr>
                            <td colspan="2" id="messageBoard"></td>
                        </tr>
                        <tr>
                            <td align="left">
                                <label for="startDate"><font size="1" face="Tahoma">Start Date</font></label>
                            </td>
                            <td width="right">
                                <input type="text" class="textfield_effect" name="startDate" id="startDate"
                                       value="<fmt:formatDate pattern='${dateFormat}' value='${today}'/>"
                                       onclick="popUpCalendar(this, form1.startDate, '<c:out value="${dateFormat}"/>',true);"
                                       style="width:89; background-color: #FFFFCC; text-align:center">
                                <img onclick="popUpCalendar(this, form1.startDate, '<c:out value="${dateFormat}"/>',true);"
                                     src="<c:url value="/images/icons/button_calendarpop.gif"/>" align="absmiddle"
                                     style="cursor: hand">
                            </td>
                        </tr>
                        <tr>
                            <td align="left">
                                <label for="endDate"><font size="1" face="Tahoma">End Date</font></label>
                            </td>
                            <td width="right">
                                <input type="text" class="textfield_effect" name="endDate" id="endDate"
                                       value="<fmt:formatDate pattern='${dateFormat}' value='${today}'/>"
                                       onclick="popUpCalendar(this, form1.endDate, '<c:out value="${dateFormat}"/>',true);"
                                       style="width:89; background-color: #FFFFCC; text-align:center">
                                <img onclick="popUpCalendar(this, form1.endDate, '<c:out value="${dateFormat}"/>',true);"
                                     src="<c:url value="/images/icons/button_calendarpop.gif"/>" align="absmiddle"
                                     style="cursor: hand">
                            </td>
                        </tr>

                    </table>

                </fieldset>

    </table>
</form>

</body>
<script type="text/javascript">

    var toolbar = new dhtmlXToolbarObject("toolbarObj");

    setupToolBar(toolbar);

</script>
</html>