<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>


<html>
<head>
    <title>QueueMaster - Change User Role<c:forEach begin="1" end="200">&nbsp;</c:forEach></title>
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
    <script language="javascript">
        var alertPath = '<c:url value="/Dialogs/SystemDialog.jsp"/>';

        var defaultRole = -1;

        function setDefault(element) {
            defaultRole = element.value;
        }

        function ensureSelected() {
            if (defaultRole == -1) {
                alertDlg(alertPath, 'dvuExclamation', 'Please set a default role.', 190, 100, 'dvuOKOnly')
                return false;
            }
            return true;
        }


        function ProcessForm() {
            if (ensureSelected()) {
                parent.progressOn();
                form1.submit();
                closeModule();
            }
        }
        function setupToolBar(toolbar) {

            toolbar.setIconsPath("<c:url value="/images/icons/" />");
            toolbar.addButton('btnNext', 0, "Save & Close", "button_save.gif", null);
            toolbar.setItemToolTip('btnNext', 'Save and close the dialog');
            toolbar.addSeparator("sep", 1);
            toolbar.addButton('btnCancel', 2, "Cancel", "button_cancel.gif", null);
            toolbar.setItemToolTip('btnCancel', 'Cancel');

            toolbar.attachEvent("onClick", onButtonClick);

            return true;
        }

        function onButtonClick(buttonId) {
            if (buttonId == 'btnNext') {
                ProcessForm();
            }
            else if (buttonId == 'btnCancel') {
                closeModule();
            }
        }

        function closeModule() {
            parent.closeTaskModule();
        }

    </script>
</head>
<body bgcolor="#FFFFFF" text="#000000" background="<c:url value="/images/body_fill.gif"/>" leftmargin="0" topmargin="0"
      marginwidth="0" marginheight="0">
<form action="ActionSaveUserRole.jsp" method="post" name="form1">
    <input type="hidden" name="id" value="<c:out value="${param.id}"/>">
    <input type="hidden" name="location" value="<c:out value="${param.location}"/>">

    <%--Setup toolbar container--%>
    <div id="toolBarObj"></div>
    <%-- End toolbar container--%>
    <sql:setDataSource dataSource="jdbc/ads"/>
    <table class="controlbox" width="100%">
        <tr>
            <td>
                <FIELDSET>
                    <LEGEND>Default Role :</LEGEND>
                    <table class="fieldbox" width="100%" cellspacing="4">
                        <tr>
                            <td colspan="2"> Please select a default role from the list of roles below.<br>
                                This will be the primary role of the user.
                            </td>
                        </tr>
                        <tr>
                            <td colspan="2">
                                &nbsp;
                            </td>
                        <tr>
                            <td width="32%" align="right" valign="top">
                                <nobr>Assigned Roles:&nbsp;&nbsp;</nobr>
                            </td>
                            <td width="68%">
                                <%
                                    String[] roles = request.getParameterValues("roles");
                                    String role = null;
                                    for (int i = 0; i < roles.length; i++) {
                                        role = roles[i];
                                        pageContext.setAttribute("roleId", role);
                                %>
                                <sql:query var="moduleList">
                                    select * from roles where roleId = ?
                                    <sql:param value="${roleId}"/>
                                </sql:query>
                                <c:forEach items="${moduleList.rows}" var="moduleList">
                                    <input type="radio" name="defaultRole" OnClick="setDefault(this);"
                                           value="<c:out value="${moduleList.roleId}"/>"><c:out
                                        value="${moduleList.roleName}"/><br>
                                    <input type="hidden" name="roles" value="<c:out value="${moduleList.roleId}"/>">
                                </c:forEach>
                                <%
                                    }
                                %>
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
    parent.progressOff();
</script>
</html>