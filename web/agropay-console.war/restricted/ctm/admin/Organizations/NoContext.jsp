<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="util" uri="mps-util" %>

<util:noCache/>

<html>
<head>
    <title>No Context</title>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <script language="javascript" src="<c:url value="/javascript/ToolsGlobalInclude.js"/>"></script>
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
<c:url var="iconBase" value="/images"/>
<body style="cursor:default" background="<c:out value="${iconBase}"/>/body_white.gif" leftmargin="8" topmargin="8"
      marginwidth="0" marginheight="0">
<table class="infotableborder" width="100%" border="0" cellspacing="0" cellpadding="0">
    <tr>
        <td>
            <table class="infotable" width="100%" border="0" cellspacing="0" cellpadding="2">
                <tr>
                    <td valign="top" width="40"><img src="<c:out value="${iconBase}"/>/icons/biginfo.gif" width="30"
                                                     height="22"></td>
                    <td width="100%"><b>Manage Organizations.</b></td>
                </tr>
                <tr>
                    <td valign="top" colspan="2">
                        <BR>
                        <ul>
                            <li>Organizations appear to the left and are sorted by location code using the letter strip
                                above this message.
                                <br><br>
                            <li>You can create and view trouble tickets based on the location you have selected.</li>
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
<script type="text/javascript">
    //parent.document.getElementById("iframe1").src="OrganizationsListView.jsp";
</script>
