<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>

<head>
    <title>No Context</title>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <style>
        .infotable {
            border-right: 0px #F7F7FF solid;
            border-top: 0px #F7F7FF solid;
            border-bottom: 0px #F7F7FF solid;
            background-color: #F7F7FF;
            table-layout: fixed;
        }

        .infotableborder {
            border-left: 1px #9CBEE7 solid;
            border-right: 1px #9CBEE7 solid;
            border-top: 1px #9CBEE7 solid;
            border-bottom: 1px #9CBEE7 solid;
        }

        .contexticon {
            border-right: 1px #9CBEE7 solid;
        }
    </style>
    <script language="javascript" src="<c:url value="/javascript/WindowTracking.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/ToolBarButtons.js"/>"></script>
    <script language="javascript">
        var barr = new Array();
        window.onunload = new Function("closeWins();");
    </script>
</head>
<body style="cursor:default" background="<c:url value="/images/body_white.gif"/>" leftmargin="8" topmargin="8"
      marginwidth="0" marginheight="0">
<table id=toolbar cellspacing="0">
    <tr>
        <td>
            <table cellspacing="0">
                <tr>
                    <td class="toolBarButton" id=btnCancel onaction="javascript:window.close();"><img
                            src="<c:url value="/images/icons/button_cancel.gif"/>" align="absmiddle">&nbsp;Close
                    </td>
                </tr>
            </table>
        </td>
    </tr>
</table>
<table class="infotableborder" width="100%" border="0" cellspacing="0" cellpadding="0">
    <tr>
        <td>
            <table class="infotable" width="100%" border="0" cellspacing="0" cellpadding="2">
                <tr>
                    <td valign="top" width="40"><img src="<c:url value="/images/icons/biginfo.gif"/>" width="30"
                                                     height="22"></td>
                    <td width="100%"><b>QueueMaster - Password Change.</b></td>
                </tr>
                <tr>
                    <td valign="top" colspan="2">
                        <BR>
                        <ul>
                            <li><c:out value="${param.result}"/></li>
                        </ul>
                    </td>
                </tr>
            </table>
        </td>
    </tr>
</table>
<script>
    var btn;
    btn = document.getElementById("btnCancel");
    createButton(btn);
    btn.setEnabled(true);
</script>
</body>
</html>

