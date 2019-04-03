<%@ page import="com.mps.transfers.domain.business.ReportController" %>
<%@ page import="com.mps.transfers.domain.model.views.ReportGroup" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>


<html>
<head>
    <title>Agility Dataflow Systems QueueMaster - Edit Report Group Information<c:forEach begin="1"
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


    <script language="javascript" src="<c:url value="/javascript/ToolBarButtons.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/Alerts.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/gen_Validatorv31.js"/>"></script>
    <script language="javascript">
        var alertPath = '<c:url value="/Dialogs/SystemDialog.jsp"/>';
        var assignedModules = new Array();

        function ProcessForm() {
            var roleCode;
            var selectedRoles = "";
            if (document.form1.onsubmit()) {
                var key;
                for (key in assignedModules) {
                    if (key != null) {
                        roleCode = assignedModules[key];
                        if (roleCode != null) {
                            selectedRoles = selectedRoles + "|" + roleCode;
                        }
                    }
                }
                var activeCheckBox = document.getElementById("active");
                if (activeCheckBox.checked) {
                    document.getElementById("active").value = "true";
                } else {
                    document.getElementById("active").value = "false";
                }
                //then set the html variable
                document.getElementById("selectedRoles").value = selectedRoles;
                document.form1.submit();
            }

            parent.reLoadWindow();
        }

        function showNoContext() {
            window.location.replace('NoContext.jsp');
        }


        function handleRoleSelection(element) {
            <%--use an associative array to store selected roles--%>
            var value = element.value;
            var id = element.id;
            if (element.checked) {
                assignedModules["" + id + ""] = value;
            } else {
                assignedModules["" + id + ""] = null;
            }
        }

        function setupToolBar(toolbar) {

            toolbar.setIconsPath("<c:url value="/images/icons/" />");

            toolbar.addButton('btnSave', 0, "Save", "document_ok.gif", "document_ok.gif");
            toolbar.setItemToolTip('btnSave', 'Save report group');
            toolbar.addSeparator("sep", 1);
            toolbar.addButton('btnClose', 2, "Close", "button_close.gif", "button_cancel.gif");
            toolbar.setItemToolTip('btnClose', 'Close');

            toolbar.attachEvent("onClick", onButtonClick);

            return true;
        }

        function onButtonClick(buttonId) {
            if (buttonId == 'btnSave') {
                //document.forms["form1"].submit();
                ProcessForm();

            }
            else if (buttonId == 'btnClose') {
                parent.loadNoContext();
            }
        }
    </script>

</head>

<c:set var="assignedFrameWidth" value="250"/>
<%--<body bgcolor="#FFFFFF" text="#000000" background="<c:url value="/images/body_fill.gif"/>" leftmargin="0" topmargin="0"--%>
<body bgcolor="#FFFFFF" text="#000000" background="<c:url value="/images/body_fill.gif"/>"
      leftmargin="0" topmargin="0"
      marginwidth="0" marginheight="0">
<form action="actionSaveReportGroup.jsp" method="post" name="form1" id="form1">
    <input type="hidden" name="groupId" value="<c:out value="${param.groupId}"/>">
    <input type="hidden" name="selectedRoles" id="selectedRoles" value="">
    <input type="hidden" name="action" value="${param.action}">

    <%--Setup toolbar container--%>
    <div id="toolBarObj"></div>
    <%-- End toolbar container--%>

    <%
        Long id = new Long(0);
        int reportGroupCount = 0;
        String action = request.getParameter("action");
        ReportGroup reportGroup = null;
        try {
            ReportController reportController = ReportController.getInstance();

            String groupId = request.getParameter("groupId");

            if (groupId != null && !groupId.trim().equals("")) {
                id = new Long(request.getParameter("groupId"));
            }

            if (action.equals("new")) {
                reportGroup = new ReportGroup();
            } else if (action.equals("update")) {
                reportGroup = reportController.getReportGroupById(id);
            }
            if (id > 0) {
                reportGroupCount = reportController.getReportCountByReportGroup(id);
            }

        } catch (Exception ex) {
            ex.printStackTrace();
        }


        pageContext.setAttribute("reportGroup", reportGroup);
        pageContext.setAttribute("reportGroupCount", reportGroupCount);
    %>
    <table class="controlbox" width="80%">
        <tr valign="top">
            <td>
                <FIELDSET>
                    <LEGEND>Report Group Details :</LEGEND>
                    <table class="fieldbox" width="70%" cellspacing="4">
                        <tr>
                            <td width="32%" align="right">
                                <label for="groupName"><font size="1" face="Tahoma"><b>Group
                                    Name:&nbsp;&nbsp;</b><em><font color="red">*</font></em></font></label>
                            </td>
                            <td width="68%" align="left">
                                <input type="text" class="textfield_effect" id="groupName" name="groupName" size="30"
                                       value="${reportGroup.groupName}" maxlength="50">
                            </td>
                        </tr>
                        <tr>
                            <td valign="top" width="32%" align="right">
                                <label for="groupDescription"><font size="1"
                                                                    face="Tahoma"><b>Description:&nbsp;&nbsp;</b><em><font
                                        color="red">*</font></em></font></label>
                            </td>
                            <td>
                                <textarea rows="4" cols="40" id="groupDescription"
                                          name="groupDescription">${reportGroup.groupDescription}</textarea>
                            </td>
                        </tr>
                        <tr>
                            <td width="32%" align="right">
                                <label for="city"><font size="1"
                                                        face="Tahoma"><b>Active:&nbsp;&nbsp;</b></font></label>
                            </td>
                            <td class=cell style="width:60px;">
                                <input type="checkbox" name="active" value="${reportGroup.active}">
                            </td>
                        </tr>
                        <tr>
                            <td width="50%" align="right">
                                <label><font size="1" face="Tahoma"><b>Report count:&nbsp;&nbsp;</b></font></label>
                            </td>
                            <td width="68%">

                                <label><a
                                        href="ReportGroupReportsDisplay.jsp?groupId=${param.groupId}&groupName=${reportGroup.groupName}"><font
                                        size="1" face="Tahoma">${reportCount}</font></a></label>

                            </td>
                        </tr>
                        <tr>
                            <td valign="top" width="32%" align="right">
                                <label for="city"><font size="1" face="Tahoma"><b>Assigned
                                    Roles:&nbsp;&nbsp;</b><em><font color="red">*</font></em></font></label>
                            </td>
                            <td>
                                <iframe name="iframe1"
                                        src="AssignedRolesList.jsp?assignedFrameWidth=${assignedFrameWidth}&groupId=${param.groupId}"
                                        style="position: relative; top: 0; left: 0; width: ${assignedFrameWidth}px; height: 150px;"></iframe>
                            </td>
                        </tr>
                    </table>
                </FIELDSET>
            </td>
        </tr>
    </table>
</form>
<script>
    var frmvalidator = new Validator("form1");
    frmvalidator.EnableMsgsTogether();
    frmvalidator.addValidation("groupName", "req", "Please enter a group name");
    frmvalidator.addValidation("groupDescription", "req", "Please enter a group description");


    var toolbar = new dhtmlXToolbarObject("toolbarObj");

    setupToolBar(toolbar);

    var active = document.getElementById("active");
    if (${reportGroup.active}) {
        active.checked = true;
    } else {
        active.checked = false;
    }

</script>
</body>

</html>