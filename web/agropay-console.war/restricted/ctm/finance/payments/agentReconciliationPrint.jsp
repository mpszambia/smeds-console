<%@ page import="com.mps.transfers.domain.business.interfaces.SecurityControllerInterface" %>
<%@ page import="com.mps.transfers.security.web.views.User" %>
<%@ page import="com.mps.transfers.spring.SpringApplicationContext" %>
<%@ page import="java.sql.Timestamp" %>
<%@ taglib prefix="util" uri="mps-util" %>
<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: May 10, 2012
  Time: 12:45:45 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<util:noCache/>

<%
    User currentUser = new User();
    String agentName = "";
    try {
        currentUser = (User) session.getAttribute(User.SessionAttributeName);

        long agentId = new Long(request.getParameter("agentId"));
        SecurityControllerInterface securityController = (SecurityControllerInterface) SpringApplicationContext.getApplicationContext().getBean("securityController");
        User agent = securityController.getPlainUserById(agentId);

        if (agent != null && agent.getUserId() > 0) {
            agentName = agent.getUserNames();
        }

    } catch (Exception ex) {
        ex.printStackTrace();
    }
    Timestamp now = new Timestamp(System.currentTimeMillis());
    pageContext.setAttribute("currentUser", currentUser);
    pageContext.setAttribute("agentName", agentName);
    pageContext.setAttribute("now", now);
%>

<html>
<head><title>Agent Reconciliation Report</title>

    <style type="text/css">
        BODY {
            font-family: verdana;
            font-size: 12px;
        }

        .tableHeader {
            font-family: verdana;
            font-weight: bolder;
            font-size: 12px;
        }

        .tableHeaderData {
            font-family: verdana;
            /*font-weight: bolder;*/
            font-size: 12px;
        }

        .tableFooter {
            font-family: verdana;
            font-weight: bolder;
            color: #666666;
            font-size: 12px;
        }

        .tableHeaderLabel {
            font-family: verdana;
            font-weight: bolder;
            /*font-size: medium;*/
            font-size: 12px;
        }

        .tableData {
            font-family: verdana;
            font-weight: normal;
            font-size: 12px;
        }

        .specialBlackBottomLine {
            border-bottom-color: #000000;
            border-bottom-style: solid;
            border-bottom-width: 1px;
        }
    </style>
</head>
<body style="margin:0px;">
<sql:setDataSource dataSource="jdbc/ads"/>
<c:set var="dateTimeFormat" value="d/M/yyyy HH:mm:ss"/>
<c:set var="timeFormat" value="HH:mm:ss"/>
<c:set var="dateFormat" value="MMM, d yyyy"/>

<div id="reconciliationSummary">
    <table width="300px">
        <tr>
            <td><img src="<c:url value="/images/KwachaMover_logo_report.jpg"/> " alt=""></td>
            <td></td>
        </tr>
        <tr>
            <td class="tableHeaderLabel" colspan="2">Agent Reconciliation Report</td>
        </tr>
        <tr>
            <td class="tableHeader">Agent Name</td>
            <td align="Left" class="tableHeaderData">${agentName}</td>
        </tr>
        <tr>
            <td class="tableHeader">Date</td>
            <td align="Left" class="tableHeaderData"><fmt:formatDate value="${now}" pattern="${dateFormat}"/></td>
        </tr>
        <tr>
            <td class="tableHeader">Time</td>
            <td align="Left" class="tableHeaderData"><fmt:formatDate value="${now}" pattern="${timeFormat}"/></td>
        </tr>
        <tr style="display:none;">
            <td class="tableHeader">Printed By:</td>
            <td align="Left" class="tableHeaderData">${currentUser.userNames}</td>
        </tr>
    </table>
</div>
<br/>

<div id="reconciliationDetails">
    <table width="100%">
        <tr class="tableHeader">
            <td>Book #</td>
            <td>Receipt #</td>
            <td>Transfer #</td>
            <td>Trans. Type</td>
            <td>Status</td>
            <td>Confirmation Time</td>
            <td>Confirmed By</td>

        </tr>
        <sql:query var="reconciliationResultList">
            SELECT tr.bookSerialNumber,tr.pageSerialNumber,tr.transferNumber,tr.transactionType,tr.state,tr.confirmationTime,tr.confirmedBy,u.firstName,u.lastName FROM transfer_receipts tr
            JOIN users u ON u.userId = tr.confirmedBy
            WHERE u.latest = true AND tr.agentId = ? AND DATE(tr.confirmationTime) = CURDATE()
            ORDER BY ABS(tr.bookSerialNumber),ABS(tr.pageSerialNumber);
            <sql:param value="${param.agentId}"/>
        </sql:query>
        <c:forEach items="${reconciliationResultList.rows}" var="receipt">
            <tr class="tableData">
                <td>${receipt.bookSerialNumber}</td>
                <td>${receipt.pageSerialNumber}</td>
                <td>${(receipt.transferNumber != ""?receipt.transferNumber:"-")}</td>
                <td>${(receipt.transactionType != ""?receipt.transactionType:"-")}</td>
                <td>${(receipt.state != null?receipt.state:'Unclassified')}</td>
                <td><fmt:formatDate value="${receipt.confirmationTime}" pattern="${dateTimeFormat}"/></td>
                <td>${receipt.firstName} ${receipt.lastName}</td>

            </tr>
        </c:forEach>


    </table>
</div>
<br/>

<div id="reconciliationFooter">
    <table width="auto" align="left">
        <tr>
            <td class="tableHeader">Agent Name</td>
            <td align="Left" class="tableHeaderData">${agentName}</td>
            <td>&nbsp;</td>
            <td class="tableHeader">Manager</td>
            <td align="Left" class="tableHeaderData">${currentUser.userNames}</td>
        </tr>
        <tr>
            <td>&nbsp;</td>
            <td>&nbsp;</td>
        </tr>
        <tr>
            <td class="tableHeader">Signature</td>
            <td align="Left" class="specialBlackBottomLine">&nbsp;</td>
            <td>&nbsp;</td>
            <td class="tableHeader">Signature</td>
            <td align="Left" class="specialBlackBottomLine">&nbsp;</td>
        </tr>
    </table>
</div>

</body>
<script type="text/javascript">
    window.print();
</script>
</html>