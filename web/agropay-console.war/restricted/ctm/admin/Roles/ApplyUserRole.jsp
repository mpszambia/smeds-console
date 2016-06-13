<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>

<head>
    <title>MPS Apply User Role<c:forEach begin="1" end="200">&nbsp;</c:forEach></title>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <style>BODY {
        border: 0;
        margin: 0;
        cursor: default;
    }</style>
    <script language="javascript" src="<c:url value="/javascript/ToolBarButtons.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/Alerts.js"/>"></script>
    <script language="javascript">
        var alertPath = '<c:url value="/Dialogs/SystemDialog.jsp"/>';

        function ProcessForm() {
            if (alertDlg(alertPath, 'dvuQuestion', "Are you sure you want to apply the selected profile to this user?", 0, 0, 'dvuYesNo', "", true) == "yes") {
                form1.submit();
            }
        }
    </script>
</head>
<body background="<c:url value="/images/body_fill.gif"/>" leftmargin="0" topmargin="0" marginwidth="0" marginheight="0">
<form name="form1" action="ActionUpdateUserRole.jsp" method="post">
    <table id=toolbar cellspacing="0">
        <tr>
            <td>
                <table cellspacing="0">
                    <tr>
                        <td class="toolBarButton" id=btnSave onaction="javascript:ProcessForm(form1)"><img
                                src="<c:url value="/images/icons/button_save.gif"/>" align="absmiddle" width="16"
                                height="20">&nbsp;Apply and Close
                        </td>
                        <td class="toolBarButton" id=btnCancel onaction="javascript:window.close();"><img
                                src="<c:url value="/images/icons/button_cancel.gif"/>" align="absmiddle">&nbsp;Cancel
                        </td>
                    </tr>
                </table>
            </td>
        </tr>
    </table>
    <table class="controlbox" width="100%">
        <tr>
            <td valign="top">
                <FIELDSET>
                    <LEGEND>Available User Roles:</LEGEND>
                    <table class="fieldbox" width="100%">
                        <tr>
                            <td nowrap align="center" valign="middle">
                                <%--
                                if resultSet.bof and resultSet.eof then
                                response.write ("There are no UAP's available.")
                                else
                                %>
                                <select style="width: 100%" name="IntUserRole">
                                <%
                                resultSet.movefirst
                                do while not resultSet.eof
                                %>
                                <option  value="<%=resultSet("intUserRole")%>"><%=resultSet("txtUserRoleName")%></option>
                                <%
                                resultSet.movenext
                                loop
                                %>
                                </select>
                                <%
                                end if
                                --%>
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
    var btn;
    btn = document.getElementById("btnSave");
    createButton(btn);
    <%--
    if resultSet.eof = true and resultSet.bof = true then
    %>
    btn.setEnabled(false);
    <%
    else
    --%>
    btn.setEnabled(true);
    <%--
    end if
    --%>
    btn = document.getElementById("btnCancel");
    createButton(btn);
    btn.setEnabled(true);
</script>
</html>
