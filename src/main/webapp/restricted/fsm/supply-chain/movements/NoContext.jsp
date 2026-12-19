<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>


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
    <script type="text/javascript">
        function displayNewGroupForm() {
            window.location.replace('EditReportGroup.jsp?action=new');
        }
    </script>
</head>
<c:url var="iconBase" value="/images"/>
<body style="cursor:default" background="<c:url value="/images/body_white.gif"/>" leftmargin="0" topmargin="0"
      marginwidth="0" marginheight="0">
<table class="infotableborder" width="100%" border="0" cellspacing="0" cellpadding="0">
    <tr>
        <td>
            <table class="infotable" width="100%" border="0" cellspacing="0" cellpadding="2">
                <tr>
                    <td valign="top" width="40">
                        <c:if test="${not empty param.moduleIcon}">
                            <img src="<c:url value="/images/modIcons/${param.moduleIcon}"/>" width="32" height="32">
                        </c:if>
                    </td>
                    <td width="100%"><b>Used to manage product stock.</b></td>
                </tr>
                <tr>
                    <td valign="top" colspan="2">
                        <BR>
                        <ul>
                            <li> The grid shows current Stock Movement requests</li>
                            <li> Select a Stock Movement Request you would like to view in detail.</li>
                            <li> Use the 'Add Stock' and 'Transfer Stock' buttons in the module toolbar to receive or
                                move stock between locations.
                            </li>
                            <br><br>
                            <br><br>
                        </ul>
                    </td>
                </tr>

            </table>
        </td>
    </tr>
</table>
<br>
</body>
