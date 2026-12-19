<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>


<html>
<head>
    <title>No Context</title>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <style>
        .infotable {
            border-right: 5px #F7F7FF solid;
            border-top: 5px #F7F7FF solid;
            border-bottom: 5px #F7F7FF solid;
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
</head>


<body style="cursor:default" background="<c:url value="/images/body_white.gif"/>" leftmargin="8" topmargin="8"
      marginwidth="0" marginheight="0">
<table class="infotableborder" width="100%" border="0" cellspacing="0" cellpadding="0">
    <tr>
        <td>
            <table class="infotable" width="100%" border="0" cellspacing="0" cellpadding="2">
                <tr>
                    <td valign="top" width="24" height="24"><img
                            src="<c:url value="/images/icons/favicon.ico"/>"></td>
                    <td width="100%"><b>Welcome to Lafarge<i><b>QMaster</b></i></b></td>
                </tr>
                <tr>
                    <td valign="top" colspan="2">
                        <BR>
                        <ul>
                            <li>${currentUser.currentRole.roleName} modules appear in the ribbon at the top.
                                <br>
                                <br>
                            <li>Each module helps you perform specific tasks within the QMaster application.</li>
                            <br>
                            <br>
                            <li>Clicking on an icon in the ribbon loads the module.</li>
                            <br>
                            <br>
                        </ul>
                    </td>
                </tr>

            </table>
        </td>
    </tr>
</table>
<br>
</body>
</html>

