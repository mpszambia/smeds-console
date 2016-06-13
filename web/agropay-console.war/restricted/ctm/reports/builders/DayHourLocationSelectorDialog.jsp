<%@ page import="com.ads.rda.bridgeflow.console.ConsoleApplicationCore" %>
<%@ page import="com.ads.rda.bridgeflow.persistence.artefacts.dto.WeighStation" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.Date" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: May 11, 2012
  Time: 2:35:26 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<html>
<head><title>${param.reportName} Weigh Station & Day Selector</title>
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
            var selectedBranchObject = document.getElementById("selectedBranch");
            var selectedBranchId = selectedBranchObject.value;
            var index = selectedBranchObject.selectedIndex;
            var selectedBranchName = selectedBranchObject.options[index].text;
            var selectedDate = document.getElementById("selectedDate").value;
            var selectedHour = document.getElementById("selectedHour").value;
            var params = '&startDate=' + selectedDate + '&branchName=' + selectedBranchName + '&branchId=' + selectedBranchId + '&hourOfDay=' + selectedHour;
            var url = '<c:url value="ReportViewer.jsp??reportName=${param.reportName}"/>' + params;

            if (selectedDate.length > 0) {
                parent.displayBIRTViewer(url);
                closeWindow();
            } else {
                if (selectedBranchId.length == 0) {
                    alert("Please select a branch to run the report for.");
                }
                if (selectedDate.length == 0) {
                    alert("Please select a date for the report.");
                }
                return false;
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

<c:set var="dateFormat" value="yyyy-MM-dd"/>
<body bgcolor="#FFFFFF" text="#000000" background="<c:url value="/images/body_fill.gif"/>"
      leftmargin="0" topmargin="0" marginwidth="0" marginheight="0">
<form action="<c:url value="../ReportViewer.jsp?"/>" method="post" name="form1" id="form1">
    <input type="hidden" name="reportName" value="<c:out value="${param.reportName}"/>">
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
                                <label for="selectedStation"><font size="1" face="Tahoma">Weigh Station<em><font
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
        <tr>
            <td>
                <FIELDSET>
                    <LEGEND>Date Selection :</LEGEND>
                    <table class="fieldbox" width="100%" cellspacing="4">
                        <tr></tr>
                        <tr></tr>
                        <tr></tr>
                        <tr></tr>
                        <tr>
                            <td align="right">
                                <label for="selectedDate"><font size="1" face="Tahoma">Report Date:</font></label>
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

        <tr>
            <td>
                <FIELDSET>
                    <LEGEND>Hour Selection:</LEGEND>
                    <table class="fieldbox" width="100%" cellspacing="4">
                        <tr>
                            <td align="right">
                                <label for="selectedHour"><font size="1" face="Tahoma">Hour<em><font
                                        color="red">*</font></em></font></label>
                            </td>
                            <td width="68%">
                                <select class="textfield_effect" id="selectedHour">

                                    <option value="0">0</option>
                                    <option value="1">1</option>
                                    <option value="2">2</option>
                                    <option value="3">3</option>
                                    <option value="4">4</option>
                                    <option value="5">5</option>
                                    <option value="6">6</option>
                                    <option value="7">7</option>
                                    <option value="8">8</option>
                                    <option value="9">9</option>
                                    <option value="10">10</option>
                                    <option value="11">11</option>
                                    <option value="12">12</option>
                                    <option value="13">13</option>
                                    <option value="14">14</option>
                                    <option value="15">15</option>
                                    <option value="16">16</option>
                                    <option value="17">17</option>
                                    <option value="18">18</option>
                                    <option value="19">19</option>
                                    <option value="20">20</option>
                                    <option value="21">21</option>
                                    <option value="22">22</option>
                                    <option value="23">23</option>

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