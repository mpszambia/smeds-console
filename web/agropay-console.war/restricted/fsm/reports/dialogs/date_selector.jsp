<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="java.util.Date" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%--
  Created by IntelliJ IDEA.
  User: marcus
  Date: Dec 21, 2009
  Time: 12:01:17 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    pageContext.setAttribute("currentUser", currentUser);
    Date today = new Date();
    pageContext.setAttribute("today", today);
%>
<html>
<head>
    <title>Date Range Selector</title>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <style>
        BODY {
            border: 0;
            margin: 0;
            cursor: default;
        }
    </style>


    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">

    <script src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcommon.js"/>"></script>
    <script src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
    <script src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcontainer.js"/>"></script>

    <script language="javascript" src="<c:url value="/javascript/ToolBarButtons.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/Alerts.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/popcalendar.js"/>"></script>
    <script type="text/javascript">
        function runReport() {
            var selectedDate = document.getElementById("selectedDate").value;
            var branchId = "${currentUser.location.locationId}";
            var branchName = "${currentUser.location.locationName}";
            var params = '&startDate=' + selectedDate + '&branchId=' + branchId + '&branchName=' + branchName;

            var url = '<c:url value="ReportViewer.jsp?reportName=${param.reportName}&reportType=${param.reportType}"/>' + params;
            if (selectedDate.length > 0) {
                parent.displayBIRTViewer(url);
                closeWindow();
            }
        }

        function closeWindow() {
            parent.closeWindow();
        }

        function setupToolBar(toolbar) {

            toolbar.setIconsPath("<c:url value="/images/icons/" />");
            toolbar.addButton('btnRun', 0, "Run", "gear_find.png", null);
            toolbar.setItemToolTip('btnRun', 'Run report');
            toolbar.addSeparator("sep", 1);
            toolbar.addButton('btnCancel', 2, "Cancel", "button_close.gif", null);
            toolbar.setItemToolTip('btnCancel', 'Cancel');

            toolbar.attachEvent("onClick", onButtonClick);

            return true;
        }

        function onButtonClick(buttonId) {
            if (buttonId === 'btnRun') {
                runReport()
            }
            else if (buttonId === 'btnCancel') {
                closeWindow();
            }
        }

    </script>

</head>

<c:set var="dateFormat" value="yyyy-MM-dd"/>
<body bgcolor="#FFFFFF" text="#000000" background="<c:url value="/images/body_fill.gif"/>"
      leftmargin="0" topmargin="0" marginwidth="0" marginheight="0">
<form action="#" method="post" name="form1" id="form1">
    <input type="hidden" name="reportName" value="<c:out value="${param.reportName}"/>">
    <input type="hidden" name="reportType" value="<c:out value="${param.reportType}"/>">
    <%--Setup toolbar container--%>
    <div id="toolBarObj"></div>
    <%-- End toolbar container--%>
    <table class="controlbox" width="100%">
        <tr>
            <td>
                <FIELDSET>
                    <LEGEND>Date Selection :</LEGEND>
                    <table class="fieldbox" width="100%" cellspacing="4">
                        <tr>
                            <td align="left">
                                <label for="selectedDate"><font size="1" face="Tahoma">Date</font></label>
                            </td>
                            <td width="right">
                                <input type="text" class="textfield_effect" name="selectedDate" id="selectedDate"
                                       value="<fmt:formatDate pattern='${dateFormat}' value='${today}'/>"
                                       onclick="popUpCalendar(this, form1.selectedDate, '<c:out
                                               value="${dateFormat}"/>',true);"
                                       style="width:89; background-color: #FFFFCC; text-align:center">
                                <img onclick="popUpCalendar(this, form1.selectedDate, '<c:out
                                        value="${dateFormat}"/>',true);"
                                     src="<c:url value="/images/icons/button_calendarpop.gif"/>" align="absmiddle"
                                     style="cursor: hand">
                            </td>
                        </tr>
                    </table>
                </FIELDSET>
            </td>
        </tr>
    </table>
</form>
</body>
<script>
    var toolbar = new dhtmlXToolbarObject("toolbarObj");

    setupToolBar(toolbar);
</script>
</html>  