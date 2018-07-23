<%@ page import="com.mps.util.scheduler.quartz.QuartzScheduledTask" %>
<%@ page import="com.mps.util.scheduler.quartz.QuartzScheduledTaskUtil" %>
<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Dec 9, 2010
  Time: 2:30:44 AM
  To change this template use File | Settings | File Templates.
--%>

<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>


<html>
<head>
    <title>Agility Dataflow Systems QueueMaster - Scheduled Task Information<c:forEach begin="1"
                                                                                       end="200">&nbsp;</c:forEach></title>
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


    <script language="javascript" src="<c:url value="/javascript/Alerts.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/gen_Validatorv31.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/scripts.js"/>"></script>

    <script language="javascript">
        var alertPath = '<c:url value="/Dialogs/SystemDialog.jsp"/>';
        var assignedModules = new Array();

        function ProcessForm() {
            if (document.form1.onsubmit()) {
                document.form1.submit();
            }
        }

        function setupToolBar(toolbar) {

            toolbar.setIconsPath("<c:url value="/images/icons/" />");

            toolbar.addButton('btnSave', 0, "Save", "document_ok.gif", "document_ok.gif");
            toolbar.setItemToolTip('btnSave', 'Save task');
            toolbar.addSeparator("sep", 1);
            toolbar.addButton('btnClose', 2, "Close", "button_close.gif", "button_cancel.gif");
            toolbar.setItemToolTip('btnClose', 'Close');

            toolbar.attachEvent("onClick", onButtonClick);

            return true;
        }

        function onButtonClick(buttonId) {
            if (buttonId == 'btnSave') {

                <%--synchronizeScheduler('${scheduledTask.cronExpression}');--%>
                document.forms["form1"].submit();

                parent.reLoadWindow();
            }
            else if (buttonId == 'btnClose') {
                var contextUrl = "NoContext.jsp";
                parent.loadNoContext(contextUrl);
            }
        }
    </script>
</head>

<sql:setDataSource dataSource="jdbc/ads"/>
<c:set var="assignedFrameWidth" value="250"/>
<c:set var="assignedFrameWidth" value="250"/>

<body bgcolor="#FFFFFF" text="#000000" leftmargin="0" topmargin="0" marginwidth="0" marginheight="0">

<form action="ActionSaveScheduledTask.jsp" method="post" name="form1">
    <input type="hidden" name="scheduleId" value="<c:out value="${param.scheduleId}"/>">
    <input type="hidden" name="action" value="${param.action}">

    <%--Setup toolbar container--%>
    <div id="toolBarObj"></div>
    <%-- End toolbar container--%>

    <%
        Long id;
        String action = request.getParameter("action");
        String task = request.getParameter("task");
        QuartzScheduledTask scheduledTask = null;
        Boolean active = false;
        Boolean scheduled = false;

        if (action.equalsIgnoreCase("new")) {
            scheduledTask = new QuartzScheduledTask();
        } else if (action.equalsIgnoreCase("update")) {
            id = new Long(request.getParameter("scheduleId"));

            scheduledTask = QuartzScheduledTaskUtil.getScheduledTasks(" WHERE scheduleId = " + id).get(0);

            active = scheduledTask.getActive();
            scheduled = scheduledTask.getScheduled();
        }

        pageContext.setAttribute("scheduledTask", scheduledTask);
        pageContext.setAttribute("active", active);
        pageContext.setAttribute("scheduled", scheduled);
        pageContext.setAttribute("action", action);
        pageContext.setAttribute("task", task);

    %>

    <table class="controlbox" width="80%">
        <tr valign="top">
            <td>
                <FIELDSET>
                    <LEGEND>Scheduled Task Details :</LEGEND>
                    <table class="fieldbox" width="100%" cellspacing="4">
                        <tr>
                            <td width="30%" align="right">
                                <label for="txtTaskName"><font size="1" face="Tahoma"><b>Task
                                    Name:&nbsp;&nbsp;</b><em><font
                                        color="red">*</font></em></font></label>
                            </td>
                            <td width="70%" align="left">
                                <input type="text" class="textfield_effect" id="txtTaskName" name="txtTaskName"
                                       value="${scheduledTask.taskName}" size="40" onfocus="highlight(event);"/>
                            </td>

                        </tr>
                        <tr>
                            <td width="40%" align="right">
                                <label for="txtTaskDescription"><font size="1" face="Tahoma"><b>Task Description:&nbsp;&nbsp;</b><em><font
                                        color="red">*</font></em></font></label>
                            </td>
                            <td width="60%" align="left">
                            <textarea onfocus="highlight(event);"
                                      onblur="capitalizeFirstWord(this);ensurePhraseHasPeriod(this);highlight(event);"
                                      tabindex="11" class="textarea_effect" name="txtTaskDescription"
                                      id="txtTaskDescription"
                                      cols="50" rows="3">${scheduledTask.taskDescription}</textarea>
                            </td>
                        </tr>
                        <tr>

                            <c:choose>
                                <c:when test="${action == 'new'}">
                                    <c:choose>

                                        <c:when test="${task == 'email'}">
                                            <c:set var="columns" value=" mailerId,taskName "/>
                                            <c:set var="tables" value=" mailer "/>
                                            <c:set var="constraints" value=" active = true"/>
                                            <c:set var="order" value=" taskName "/>

                                            <sql:query var="mailerTasks">
                                                select <c:out value="${columns}"/> from <c:out value="${tables}"/> where
                                                <c:out escapeXml="false" value="${constraints}"/> order by <c:out
                                                    value="${order}"/>

                                            </sql:query>

                                            <td width="30%" align="right">
                                                <label for="cmbTaskType"><font size="1" face="Tahoma"><b>Select Task:&nbsp;&nbsp;</b><em><font
                                                        color="red">*</font></em></font></label>
                                            </td>

                                            <td width="70%" align="left">

                                                <select size="1" id="cmbTaskType" name="cmbTaskType">
                                                    <c:forEach items="${mailerTasks.rows}" var="row">
                                                        <c:set var="taskId" value="${row.mailerId}"/>
                                                        <c:set var="taskName" value="${row.taskName}"/>
                                                        <option id="${taskId}">${taskName}</option>
                                                    </c:forEach>

                                                </select>
                                            </td>


                                        </c:when>
                                        <c:when test="${task == 'report'}">
                                            <c:set var="columns" value=" reportId,reportName "/>
                                            <c:set var="tables" value=" canned_reports "/>
                                            <c:set var="constraints" value=" active = true"/>
                                            <c:set var="order" value=" reportName "/>

                                            <sql:query var="reportTasks">
                                                select <c:out value="${columns}"/> from <c:out value="${tables}"/> where
                                                <c:out escapeXml="false" value="${constraints}"/> order by <c:out
                                                    value="${order}"/>

                                            </sql:query>

                                            <td width="30%" align="right">
                                                <label for="cmbTaskType"><font size="1" face="Tahoma"><b>Select Task:&nbsp;&nbsp;</b><em><font
                                                        color="red">*</font></em></font></label>
                                            </td>

                                            <td width="70%" align="left">

                                                <select size="1" id="cmbTaskType" name="cmbTaskType">
                                                    <c:forEach items="${reportTasks.rows}" var="row">
                                                        <c:set var="taskId" value="${row.reportId}"/>
                                                        <c:set var="taskName" value="${row.reportName}"/>
                                                        <option id="${taskId}">${taskName}</option>
                                                    </c:forEach>

                                                </select>
                                            </td>
                                        </c:when>

                                    </c:choose>
                                </c:when>
                                <c:otherwise>
                                    <td width="30%" align="right">
                                        <label for="cmbTaskType"><font size="1" face="Tahoma"><b>Task
                                            Type:&nbsp;&nbsp;</b><em><font
                                                color="red">*</font></em></font></label>
                                    </td>
                                    <td width="70%" align="left">

                                        <select size="1" id="cmbTaskType" name="cmbTaskType">
                                            <option id="${scheduledTask.taskType}">${scheduledTask.taskType}</option>
                                            <option id="Email">Email</option>
                                            <option id="Report">Report</option>
                                        </select>
                                    </td>
                                </c:otherwise>
                            </c:choose>

                        </tr>
                        <tr>
                            <td width="30%" align="right">
                                <label for="txtGroup"><font size="1"
                                                            face="Tahoma"><b>Group:&nbsp;&nbsp;</b></font></label>
                            </td>
                            <td width="70%" align="left">
                                <input type="text" class="textfield_effect" id="txtGroup" name="txtGroup"
                                       value="${scheduledTask.groupId}" size="40" onfocus="highlight(event);"
                                       readonly="true"/>
                            </td>
                        </tr>
                        <tr>
                            <td width="30%" align="right">
                                <label for="txtExecutionTime"><font size="1" face="Tahoma"><b>Execution
                                    Time:&nbsp;&nbsp;</b><em><font
                                        color="red">*</font></em></font></label>
                            </td>
                            <td width="70%" align="left">
                                <input type="text" class="textfield_effect" id="txtExecutionTime"
                                       name="txtExecutionTime"
                                       value="${scheduledTask.cronExpression}" size="40" onfocus="highlight(event);"
                                       onblur="synchronizeScheduler('${scheduledTask.cronExpression}');"
                                       onkeyup="synchronizeScheduler('${scheduledTask.cronExpression}');"/>
                            </td>
                        </tr>
                        <tr>
                            <td width="30%" align="right">
                                <label for="chkActive"><font size="1" face="Tahoma"><b>Active:&nbsp;&nbsp;</b><em><font
                                        color="red">*</font></em></font></label>
                            </td>
                            <td width="70%" align="left">
                                <input type="checkbox" name="chkActive" id="chkActive" tabindex="-1"  <c:choose><c:when
                                        test="${scheduledTask.active}"> checked </c:when>
                                    <c:otherwise> uncheck </c:otherwise> </c:choose> onfocus="highlight(event);"/>
                            </td>
                            <td width="30%" align="right">
                                <label for="chkScheduled"><font size="1"
                                                                face="Tahoma"><b>Scheduled:&nbsp;&nbsp;</b><em><font
                                        color="red">*</font></em></font></label>
                            </td>
                            <td width="70%" align="left">
                                <input type="checkbox" name="chkScheduled" id="chkScheduled" tabindex="-1"
                                        <c:choose><c:when test="${scheduledTask.scheduled}"> checked </c:when>
                                            <c:otherwise> unchecked </c:otherwise> </c:choose>
                                       onfocus="highlight(event);" onclick="return false;"/>
                            </td>
                        </tr>
                    </table>
                </FIELDSET>
            </td>
        </tr>
    </table>


</form>

<script>
    var toolbar = new dhtmlXToolbarObject("toolbarObj");
    setupToolBar(toolbar);

    function synchronizeScheduler(initialValue) {
        if (${scheduled}) {
            var finalValue = document.getElementById('txtExecutionTime').value;
            var btn = document.getElementById('chkScheduled');
            if (initialValue != finalValue) {

                btn.checked = false;
            }
            else if (initialValue == finalValue) {
                btn.checked = true;
            }

        }
    }

</script>

</body>

</html>