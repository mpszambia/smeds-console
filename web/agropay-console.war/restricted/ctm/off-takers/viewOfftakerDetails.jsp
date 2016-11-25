<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.views.Organization" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<%
    Long organizationId = Long.valueOf(request.getParameter("organizationId"));
    Organization organization = ConsoleApplicationCore.getInstance().getOrganizationResource().getOrganizationById(organizationId).getPayload();
    pageContext.setAttribute("organization", organization);

%>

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

</head>
<c:url var="iconBase" value="/images"/>
<body style="cursor:default" background="<c:url value="/images/body_white.gif"/>" leftmargin="0" topmargin="0"
      marginwidth="0" marginheight="0">
<table class="infotableborder" width="100%" border="0" cellspacing="0" cellpadding="0">
    <tr>
        <td>
            <table class="infotable" width="100%" border="0" cellspacing="0" cellpadding="2">
                <tr>
                    <td valign="top" width="40"><img src="<c:url value="/images/icons/biginfo.gif"/>" width="30"
                                                     height="22"></td>
                    <td width="100%"><b>Off-taker details.</b></td>
                </tr>
                <tr>
                    <td valign="top" colspan="2">
                        <BR>
                        <ul>
                            <li>&nbsp;&nbsp;Organization Code: ${organization.organizationCode}</li>
                            <li>&nbsp;&nbsp;Description: ${organization.description}</li>
                            <hr/>
                            <li>&nbsp;&nbsp;Name: ${organization.organizationName}</li>
                            <li>&nbsp;&nbsp;Address: ${organization.headOffice.street}</li>
                            <hr/>
                            <li>&nbsp;&nbsp;Point Of Contact: ${organization.pointOfContact}</li>
                            <li>&nbsp;&nbsp;Phone Number: ${organization.pointOfContactNumber}</li>
                            <li>&nbsp;&nbsp;Email Address: ${organization.pointOfContactEmail}</li>
                        </ul>
                    </td>
                </tr>

            </table>
        </td>
    </tr>
</table>
<br>
</body>
