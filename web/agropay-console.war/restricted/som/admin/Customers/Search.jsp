<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<html>
<head>
    <title>Search</title>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <style> BODY {
        border: 0;
        margin: 0;
        cursor: default;
    } </style>
    <script language="javascript" src="<c:url value="/javascript/Alerts.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/ToolBarButtons.js"/>"></script>
    <script Language="JavaScript">
        var alertPath = '<c:url value="/Dialogs/SystemDialog.jsp"/>';

        function ProcessForm() {
            if (!top.opener) {
                window.close();
                return;
            }
            else {
                if (form1.search.value != "") {
                    var mode;
                    if (document.getElementById("c1").checked)
                        mode = 1;
                    if (document.getElementById("c2").checked)
                        mode = 2;
                    if (document.getElementById("c3").checked)
                        mode = 3;

                    if (top.opener.document.getElementById("frmSearch"))
                        top.opener.document.getElementById("frmSearch").action = "RolesListView";
                    if (top.opener.document.getElementById("searchString"))
                        top.opener.document.getElementById("searchString").value = form1.search.value;
                    if (top.opener.document.getElementById("searchMode"))
                        top.opener.document.getElementById("searchMode").value = mode;
                    if (top.opener.document.getElementById("frmSearch"))
                        top.opener.document.getElementById("frmSearch").submit();
                    if (top.opener.parent)
                        top.opener.parent.frames["context"].location.replace("NoContext.jsp");

                    window.close();
                }
                else {
                    alertDlg(alertPath, 'dvuExclamation', ' Please enter search criteria.', 310, 170, 'dvuOKOnly');
                    return null;
                }
            }
        }
    </script>
</head>
<body style="cursor:default" bgcolor="#FFFFFF" text="#000000" background="<c:url value="/images/body_fill.gif"/>">
<form name="form1" method="post" action="" onsubmit="ProcessForm();">
    <table id=toolbar cellspacing="0">
        <tr>
            <td>
                <table cellspacing="0">
                    <tr ONSELECTSTART="return false;">
                        <td class="toolBarButton" id=btnSearch onaction="ProcessForm();"><img
                                src="<c:url value="/images/icons/view.png"/>" align="absmiddle" width="16" height="20">&nbsp;Search
                            and Close
                        </td>
                        <td class="toolBarButton" id=btnCancel onaction="window.close();"><img
                                src="<c:url value="/images/icons/button_cancel.gif"/>" align="absmiddle">&nbsp;Cancel
                        </td>
                    </tr>
                </table>
            </td>
        </tr>
    </table>
    <input type="hidden" name="id" value="<c:out value="${param.id}"/>">
    <table class="controlbox" width="100%">
        <tr>
            <td>
                <FIELDSET>
                    <LEGEND>Search For:</LEGEND>
                    <table class="fieldbox" width="100%" cellspacing="4">
                        <tr>
                            <td width="32%">
                                <nobr><input onclick="form1.search.focus();" id=c1 type="radio" name="searchtype"
                                             value="1" checked><label for="c1">Name</label></nobr>
                            </td>
                            <td width="32%">&nbsp;</td>
                        </tr>
                        <tr>
                            <td width="32%">
                                <nobr><input onclick="form1.search.focus();" id=c2 type="radio" name="searchtype"
                                             value="2"><label for="c2">Login</label></nobr>
                            </td>
                            <td width="32%">&nbsp;</td>
                        </tr>
                        <tr>
                            <td width="32%">
                                <nobr><input onclick="form1.search.focus();" id=c3 type="radio" name="searchtype"
                                             value="3"><label for="c3">Airport</label></nobr>
                            </td>
                            <td width="32%">&nbsp;</td>
                        </tr>
                        <tr>
                            <td height="30">
                                <nobr>Search Value:&nbsp;</nobr>
                            </td>
                            <td width="100%" height="30">
                                <input id="search" onenter="ProcessForm();" style="width: 94%;" type="text"
                                       name="search" size="25" value="">
                            </td>
                        </tr>
                    </table>
                </FIELDSET>
            </td>
        </tr>
    </table>
</form>
<script>
    var btn;
    btn = document.getElementById("btnSearch");
    createButton(btn);
    btn.setEnabled(true);
    btn = document.getElementById("btnCancel");
    createButton(btn);
    btn.setEnabled(true);
    form1.search.focus();
</script>
</body>
</html>