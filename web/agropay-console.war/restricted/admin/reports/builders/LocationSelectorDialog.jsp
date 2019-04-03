<%@ page import="com.ads.rda.bridgeflow.console.ConsoleApplicationCore" %>
<%@ page import="com.ads.rda.bridgeflow.persistence.artefacts.dto.WeighStation" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.Date" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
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
    <title>${param.reportName} Weigh Station Selector</title>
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
    <script type="text/javascript">

        function runReport() {
            var selectedBranchId = document.getElementById("selectedBranch").value;
            if (selectedBranchId.length > 0) {
                var url = '<c:url value="ReportViewer.jsp??reportName=${param.reportName}&branchId="/>' + selectedBranchId;
                parent.runSelectedReport('${param.reportId}', '${param.reportName}', url);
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
        ArrayList<WeighStation> locationData = new ArrayList<WeighStation>(ConsoleApplicationCore.getInstance().getWeighStations());
        pageContext.setAttribute("locationData", locationData);
    %>
</head>
<body bgcolor="#FFFFFF" text="#000000" background="<c:url value="/images/body_fill.gif"/>" leftmargin="0" topmargin="0"
      marginwidth="0" marginheight="0">
<form action="<c:url value="../ReportViewer.jsp?"/>" method="post" name="form1">
    <input type="hidden" name="reportName" value="<c:out value="${param.reportName}"/>">
    <input type="hidden" name="branch" id="branch" value="<c:out value="${param.reportName}"/>">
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
                                <label for="branch"><font size="1" face="Tahoma">Weigh Station<em><font
                                        color="red">*</font></em></font></label>
                            </td>
                            <td width="68%">
                                <select class="textfield_effect" id="selectedStation">
                                    <option value="0">All Stations</option>
                                    <c:forEach items="${locationData}" var="location">
                                        <option value="${location.stationCode}">${location.stationName}</option>
                                    </c:forEach>
                                </select>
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