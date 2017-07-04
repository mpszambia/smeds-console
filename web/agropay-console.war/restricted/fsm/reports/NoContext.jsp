<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>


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
<c:set var="module" value="${param.module}"/>
<body style="cursor:default" background="${iconBase}/body_white.gif" leftmargin="8" topmargin="8"
      marginwidth="0" marginheight="0">
<table class="infotableborder" width="100%" border="0" cellspacing="0" cellpadding="0">
    <tr>
        <td>
            <table class="infotable" width="100%" border="0" cellspacing="0" cellpadding="2">
                <c:choose>
                <c:when test="${empty param.msg}">
                <tr>
                    <td valign="top" width="40"><img src="<c:out value="${iconBase}"/>/icons/biginfo.gif" width="30"
                                                     height="22"></td>
                    <td width="100%"><b>Use to view service-wide statistics and activities.</b></td>
                </tr>
                <tr>
                    <td valign="top" colspan="2">
                        <BR>
                        <ul>
                            <li> Defined reports appear in the drop-down list above.
                                <br><br>
                            <li>A report can be run by selecting your choice from the list.
                                <br><br>
                            <li>You can print or export the data generated using the buttons in the report frame's
                                toolbar.
                            </li>
                            <br><br>
                            <li><i><b>QueueMaster Reporting Module.</b></i></li>
                            <br>
                            <br>
                        </ul>
                        </c:when>
                        <c:otherwise>
                <tr>
                    <td valign="top" width="40"><img src="<c:out value="${iconBase}"/>/icons/folder_out.gif" width="30"
                                                     height="30"></td>
                    <td width="100%"><c:out value="${param.msg}"/>:</td>
                </tr>
                <td valign="top" colspan="2">
                    <BR>
                    <ul>
                        <li> Name:
                                <c:out value="${param.first} ${param.last}"/>
                            <br><br>
                            <c:if test="${! empty param.phone}">
                        <li>Tel:
                                <c:out value="${param.phone}"/>
                            </c:if>
                            <br><br>
                            <c:if test="${! empty param.email}">
                        <li>Email:<i><a href="mailto:<c:out value="${param.email}" />"><c:out
                                value="${param.email}"/></a></i>
                            </c:if>
                    </ul>
                    </c:otherwise>
                    </c:choose>
                </td>
                </tr>

            </table>
        </td>
    </tr>
</table>
<br>
<script>
    <%--some script to refresh the inbox list--%>
    <c:if test="${! empty param.refresh}">
    parent.document.frames["iframe1"].location.reload();
    </c:if>
</script>
</body>
