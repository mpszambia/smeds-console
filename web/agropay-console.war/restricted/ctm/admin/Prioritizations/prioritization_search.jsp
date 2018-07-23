<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>


<html>
<head>
    <title><c:out value="${param.title}"/> - QueueMaster Search <c:forEach begin="1"
                                                                           end="200">&nbsp;</c:forEach></title>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <style> BODY {
        border: 0;
        margin: 0;
        cursor: default;
    } </style>
    <script language="javascript" src="<c:url value="/javascript/Alerts.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/ToolBarButtons.js"/>"></script>
    <script Language="javascript">
        alertPath = '<c:url value="/Dialogs/SystemDialog.jsp"/>';

        function ProcessForm() {
            if (!top.opener) {
                window.close();
                return;
            }
            else {
                if (form1.search.value != "") {
                    var mode = 2;//according to the receiving list, mode 2 is reference-based search
                    if (top.opener.document.getElementById("frmSearch")) {
                        top.opener.document.getElementById("frmSearch").action = "LocationVaultRecords.jsp?locationId=${param.locationId}";
                    }
                    if (top.opener.document.getElementById("search")) {
                        var variable = form1.search.value.toUpperCase();
                        variable = "'%" + variable + "%'";
                        top.opener.document.getElementById("search").value = variable;
                    }
                    if (top.opener.document.getElementById("searchMode")) {
                        top.opener.document.getElementById("searchMode").value = mode;
                    }
                    if (top.opener.document.getElementById("frmSearch")) {
                        top.opener.document.getElementById("frmSearch").submit();
                    }

                    window.close();
                }
                else {
                    alert('Please enter search criteria.');
                    return null;
                }
            }
        }

        function prepareForm() {
            //diable the entry field
            document.getElementById("search").focus();
        }
    </script>
</head>
<c:url var="iconDir" value="/images"/>
<body onload="prepareForm();" bgcolor="#FFFFFF" text="#000000" background="<c:url value="/images/body_fill.gif"/>">
<form name="form1" method="post" action="" onsubmit="ProcessForm();">
    <input type="hidden" name="locationId" value="${param.locationId}">
    <table id=toolbar cellspacing="0">
        <tr>
            <td>
                <table cellspacing="0">
                    <tr>
                        <td class="ToolBarButtons" id=btnSearch onaction="ProcessForm();"><img
                                src="<c:url value="/images/icons/view.png"/>" align="absmiddle" width="16" height="20">
                            Search and Close
                        </td>
                        <td><img src="<c:url value="/images/icons/button_seperator.gif"/>" align="absmiddle" width="12"
                                 height="20"></td>
                        <td class="ToolBarButtons" id=btnCancel onaction="window.close();"><img
                                src="<c:url value="/images/icons/button_cancel.gif"/>" align="absmiddle" width="16"
                                height="20">&nbsp;Cancel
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
                    <LEGEND>Search For:</LEGEND>
                    <table class="fieldbox" width="80%" cellspacing="4">
                        <tr>
                            <td colspan="2" width="100%" nowrap align="left"><label
                                    for="search">REFERENCE: </label></nobr>
                                <input onenter="ProcessForm();" type="text" id="search" name="search" size="25"
                                       value=""></td>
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
    document.getElementById("search").focus();
</script>
<%@ taglib prefix="html" uri="mps-html" %>
<%--<html:blockContextMenu/>--%>
</html>