<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>


<head>
    <title>No Context</title>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <script language="javascript" src="<c:url value="/javascript/ToolsGlobalInclude.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/ToolBarButtons.js"/>"></script>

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
                    <td width="100%"><b>Use to view complete details of an Agropay organization.</b></td>
                </tr>
                <tr>
                    <td valign="top" colspan="2">
                        <BR>
                        <ul>
                            <li> The grid shows Organizations registered on Agropay.</li>
                            <li> You can sort the Organizations using the column header.</li>
                            <li> A green icon shows the Organizations is active.</li>
                            <li> Select an Organizations you would like to view in detail.</li>
                            <li> Or search for a specific one using the search field.</li>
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
