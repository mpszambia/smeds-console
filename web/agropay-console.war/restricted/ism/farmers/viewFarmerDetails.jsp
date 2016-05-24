<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.views.Beneficiary" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<%
    String id = request.getParameter("farmerId");
    long farmerId = Long.parseLong(id);
    Beneficiary beneficiary = ConsoleApplicationCore.getInstance().getBeneficiaryResource().getFarmerById(farmerId).getPayload();
    String beneficiaryNumber = beneficiary.getBeneficiaryNumber();

    pageContext.setAttribute("beneficiaryNumber", beneficiaryNumber);
    pageContext.setAttribute("beneficiary", beneficiary);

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
                    <td width="100%"><b>Shows static Beneficiary details.</b></td>
                </tr>
                <tr>
                    <td valign="top" colspan="2">
                        <BR>
                        <ul>
                            <b>Beneficiary Number: ${beneficiaryNumber}</b>
                            <hr/>
                            <li>&nbsp;&nbsp;Name: ${beneficiary.firstName} ${beneficiary.lastName}</li>
                            <li>&nbsp;&nbsp;NRC: ${beneficiary.NRC}</li>
                            <li>&nbsp;&nbsp;Phone Number: ${beneficiary.activeMobileNumber}</li>
                            <li>&nbsp;&nbsp;Town: ${beneficiary.town.townName}</li>
                        </ul>
                    </td>
                </tr>
            </table>
        </td>
    </tr>

</table>
<br>
</body>
