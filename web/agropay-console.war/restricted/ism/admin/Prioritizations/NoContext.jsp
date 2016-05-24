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
        function displayNewRecordForm() {
            window.location.replace('AddVaultRecord.jsp?action=new');
        }
    </script>
</head>
<c:url var="iconBase" value="/images"/>
<c:set var="module" value="${param.module}"/>
<body style="cursor:default" background="<c:out value="${iconBase}"/>/body_white.gif" leftmargin="0" topmargin="0"
      marginwidth="0" marginheight="0">
<table class="infotableborder" width="100%" border="0" cellspacing="0" cellpadding="0">
    <tr>
        <td>
            <table class="infotable" width="100%" border="0" cellspacing="0" cellpadding="2">
                <tr>
                    <td valign="top" width="40"><img src="<c:out value="${iconBase}"/>/icons/biginfo.gif" width="30"
                                                     height="22"></td>
                    <td width="100%"><b>Use to view transactions per location.</b></td>
                </tr>
                <tr>
                    <td valign="top" colspan="2">
                        <BR>
                        <ul>
                            <li> Active branches appear in the column on the right. Select a location to view its
                                transactions.
                            </li>
                            <br><br>
                            <li>Click a transaction in the window below to view its details.</li>
                            <br><br>
                            <li>The last transaction appears at the top, with a 'green' marker.</li>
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
<%@ taglib prefix="html" uri="mps-html" %>
<html:blockContextMenu/> </html>
