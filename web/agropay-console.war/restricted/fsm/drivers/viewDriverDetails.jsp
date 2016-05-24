<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.views.Driver" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<%
    String id = request.getParameter("driverId");
    System.out.println("driverId = " + id);
    Driver driver = ConsoleApplicationCore.getInstance().getDriverResource().getDriverByDriverId(id).getPayload();
    String driverId = driver.getDriverId();
    driverId = (driverId==null || driverId.length()<1)? "Unassigned" : driverId;

    pageContext.setAttribute("driverId", driverId);
    pageContext.setAttribute("driver", driver);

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
                    <td width="100%"><b>Shows static Driver details.</b></td>
                </tr>
                <tr>
                    <td valign="top" colspan="2">
                        <BR>
                        <ul>
                            <li><b>Driver Id:</b> ${driverId}</li>
                            <li>&nbsp;&nbsp;Surname: ${driver.surname}</li>
                            <li>&nbsp;&nbsp;First Name: ${driver.firstname}</li>
                            <li>&nbsp;&nbsp;Phone Number: ${driver.phoneNumber}</li>
                            <li>&nbsp;&nbsp;National Id: ${driver.nationalIdNumber}</li>
                            <li>&nbsp;&nbsp;Carrier Id: ${driver.carrierId}</li>
                            <li>&nbsp;&nbsp;License Number: ${driver.firstDrivingLicenseNumber}</li>
                            <li>&nbsp;&nbsp;Status: ${driver.status}</li>
                        </ul>
                    </td>
                </tr>

            </table>
        </td>
    </tr>
</table>
<br>
</body>
