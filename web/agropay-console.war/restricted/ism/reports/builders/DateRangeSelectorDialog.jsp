<%@ page import="java.util.Calendar" %>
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

    <script src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
    <script src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>

    <script language="javascript" src="<c:url value="/javascript/ToolBarButtons.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/Alerts.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/popcalendar.js"/>"></script>
    <script type="text/javascript">
        function runReport() {
            var startDate = document.getElementById("startDate").value;
            var endDate = document.getElementById("endDate").value;
            var selectedField = document.getElementById("selectedField").value;

            if (startDate.length > 0 && endDate.length > 0) {
                var params = '&startDate=' + startDate + '&endDate=' + endDate + '&selectedField=' + selectedField;
                var url = '<c:url value="/restricted/reports/data/orderFulfillmentReportData.jsp?reportType=${param.reportType}&reportName=${param.reportName}&reportId=${param.reportId}"/>' + params;
                parent.setupReportGrid('${param.reportName}', '${param.reportId}', startDate, endDate);
                closeWindow();
            }
        }

        function setupToolBar(toolbar) {

            toolbar.setIconsPath("<c:url value="/images/icons/" />");
            toolbar.addButton('btnRun', 0, "Run", "query-execute.png", null);
            toolbar.setItemToolTip('btnRun', 'Run report');
            toolbar.addSeparator("sep", 1);
            toolbar.addButton('btnCancel', 2, "Cancel", "button_close.gif", null);
            toolbar.setItemToolTip('btnCancel', 'Cancel');

            toolbar.attachEvent("onClick", onButtonClick);

            return true;
        }

        function onButtonClick(buttonId) {
            if (buttonId == 'btnRun') {
                runReport()
            }
            else if (buttonId == 'btnCancel') {
                closeWindow();
            }
        }

        function closeWindow() {
            parent.closeWindow();
        }
    </script>
    <%
        Date today = new Date();
        pageContext.setAttribute("today", today);
    %>
</head>

<c:set var="dateFormat" value="yyyy-MM-dd"/>
<body bgcolor="#FFFFFF" text="#000000" background="<c:url value="/images/body_fill.gif"/>"
      leftmargin="0" topmargin="0" marginwidth="0" marginheight="0">
<form action="<c:url value="../ReportViewer.jsp?"/>" method="post" name="form1" id="form1">
    <input type="hidden" name="reportId" value="<c:out value="${param.reportId}"/>">
    <input type="hidden" name="selectedField" value="<%=Calendar.DAY_OF_MONTH%>">

    <%--Setup toolbar container--%>
    <div id="toolBarObj"></div>
    <%-- End toolbar container--%>
    <table class="controlbox" width="100%">
        <tr>
            <td>
                <FIELDSET>
                    <LEGEND>${param.reportName} Parameters:</LEGEND>
                    <table class="fieldbox" width="100%" cellspacing="4">
                        <tr>
                            <td align="right">
                                <label for="startDate"><font size="1" face="Tahoma">Select Start Date:</font></label>
                            </td>
                            <td width="left">
                                <input type="text" class="textfield_effect" name="startDate" id="startDate"
                                       value="<fmt:formatDate pattern='${dateFormat}' value='${today}'/>"
                                       onclick="popUpCalendar(this, form1.startDate, '<c:out
                                               value="${dateFormat}"/>',true);"
                                       style="width:89px; background-color: #FFFFCC; text-align:center">
                                <img onclick="popUpCalendar(this, form1.startDate, '<c:out
                                        value="${dateFormat}"/>',true);"
                                     src="<c:url value="/images/icons/button_calendarpop.gif"/>" align="absmiddle"
                                     style="cursor: hand">
                            </td>
                        </tr>
                        <tr>
                            <td align="right">
                                <label for="endDate"><font size="1" face="Tahoma">Select End Date:</font></label>
                            </td>
                            <td width="left">
                                <input type="text" class="textfield_effect" name="endDate" id="endDate"
                                       value="<fmt:formatDate pattern='${dateFormat}' value='${today}'/>"
                                       onclick="popUpCalendar(this, form1.endDate, '<c:out
                                               value="${dateFormat}"/>',true);"
                                       style="width:89px; background-color: #FFFFCC; text-align:center">
                                <img onclick="popUpCalendar(this, form1.endDate, '<c:out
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