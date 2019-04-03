<%@ page import="com.mps.ibps.business.WorksheetController" %>
<%@ page import="com.mps.ibps.data.views.Beneficiary" %>
<%@ page import="com.mps.ibps.data.views.WorkPackage" %>
<%@ page import="com.mps.security.business.SecurityController" %>
<%@ page import="com.mps.security.data.views.User" %>
<%@ page import="com.mps.utils.PaymentScheduleStates" %>
<%@ page import="com.mps.utils.WorkPackageStates" %>
<%--
 Created by IntelliJ IDEA.
 User: david.mulenga
 Date: Aug 27, 2012
 Time: 9:45:06 AM
 To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="util" uri="mps-util" %>


<c:set var="numberFormat" value="###,##0"/>
<c:set var="dateTimeFormat" value="MMM, d yyyy HH:mm:ss"/>
<c:set var="dateFormat" value="MMM, d yyyy"/>

<util:noCache/>
<%

    Beneficiary beneficiary = new Beneficiary();

    try {
        long beneficiaryId = Long.parseLong(request.getParameter("beneficiaryId"));
        beneficiary = WorksheetController.getInstance().getBeneficiaryById(beneficiaryId);
    } catch (Exception ex) {
        ex.printStackTrace();
    }

    pageContext.setAttribute("beneficiary", beneficiary);
    pageContext.setAttribute("PS_ST_CREATED", PaymentScheduleStates.PS_ST_CREATED);
    pageContext.setAttribute("PS_ST_SUBMITTED", PaymentScheduleStates.PS_ST_SUBMITTED);
    pageContext.setAttribute("PS_ST_SUCCESS", PaymentScheduleStates.PS_ST_SUCCESS);
    pageContext.setAttribute("PS_ST_FAILURE", PaymentScheduleStates.PS_ST_FAILURE);

%>
<html>
<head>
    <title>Payments History</title>

    <link rel="stylesheet" type="text/css" href="<c:url value="/css/applicationStyle.css"/>">

    <style type="text/css">
        .tableFormat {
            /*border-color: black;
            border-width: 1px;*/

            table-layout: fixed;

        }

        .tdFormat {
            /*border-color:black;
            border-width:1px;
            border-spacing:0;*/
            border-top: 1px #EEEEEE solid;
            border-left: 1px #EEEEEE solid;
            border-bottom: 1px #848284 solid;
            border-right: 1px #848284 solid;
            padding-left: 1px;
            padding-right: 1px;

        }

        .tableHeader {
            background-color: #f4a460;
            font-weight: bolder;
        }

    </style>

    <script type="text/javascript">

        function printSchedule() {
            var printContent = document.getElementById('paymentHistory');
            var window4Print = window.open('', '', '', 'left=0,top=0,width=500,height=500,top=301,left=365,resizable=1,status=0,toolbar=0');
            window4Print.document.write(printContent.innerHTML);
            window4Print.document.close();
            window4Print.focus();
            window4Print.print();
            window4Print.close();
        }

    </script>

</head>
<body>
<sql:setDataSource dataSource="jdbc/ads"/>

<div id="paymentHistory">
    <div id="scheduleMeta">
        <table>
            <tr>
                <td colspan="6" class="tblHeader" style="font-size:15px;font-weight:bolder;">Payment History</td>
            </tr>
            <tr style="font-size:13px;font-weight:bold;color:#333333;">

                <td align="right">Beneficiary Name:</td>
                <td>${beneficiary.name}</td>
                <td align="right">NRC:</td>
                <td>${beneficiary.nrc}</td>
                <td align="right">Registration Date:</td>
                <td><fmt:formatDate value="${beneficiary.registrationDate}" pattern="${dateFormat}"/></td>

            </tr>
        </table>
    </div>

    <div id="paymentDetails">
        <table class="tableFormat" width="100%">
            <tr class="tableHeader">
                <td class="tdFormat" width="90">Phone Number</td>
                <td class="tdFormat" width="77">Amount Paid</td>
                <td class="tdFormat" width="62">Unit Cost</td>
                <td class="tdFormat" width="79">Days Worked</td>
                <td class="tdFormat" width="90">Work Package</td>
                <td class="tdFormat" width="80">Start Date</td>
                <td class="tdFormat" width="80">End Date</td>
                <td class="tdFormat" width="125">Transaction Time</td>
                <td class="tdFormat" width="90">District</td>
                <td class="tdFormat">Status</td>
            </tr>

            <sql:query var="paymentsList">
                SELECT ps.scheduleId,ps.totalAmount,aw.unitCost,ps.daysWorked,wp.packageName,wp.startDate,wp.endDate,ps.creationTime,ps.state,CONCAT(d.name,'') AS 'districtName'
                FROM payment_schedules ps
                JOIN attendance_worksheets aw ON ps.worksheetId = aw.worksheetId
                JOIN districts d ON aw.districtId = d.districtId
                JOIN work_packages wp ON ps.packageId = wp.packageId
                WHERE wp.latest = true AND ps.latest = true AND ps.beneficiaryId = ?
                ORDER BY ps.creationTime DESC

                <sql:param value="${param.beneficiaryId}"/>
            </sql:query>

            <c:forEach items="${paymentsList.rows}" var="payment">
                <tr>
                    <td class="tdFormat">${payment.phoneNumber}</td>
                    <td class="tdFormat"><fmt:formatNumber value="${payment.totalAmount}"
                                                           pattern="${numberFormat}"/></td>
                    <td class="tdFormat"><fmt:formatNumber value="${payment.unitCost}" pattern="${numberFormat}"/></td>
                    <td class="tdFormat"><fmt:formatNumber value="${payment.daysWorked}"
                                                           pattern="${numberFormat}"/></td>
                    <td class="tdFormat">${payment.packageName}</td>
                    <td class="tdFormat"><fmt:formatDate value="${payment.startDate}" pattern="${dateFormat}"/></td>
                    <td class="tdFormat"><fmt:formatDate value="${payment.endDate}" pattern="${dateFormat}"/></td>
                    <td class="tdFormat"><fmt:formatDate value="${payment.creationTime}"
                                                         pattern="${dateTimeFormat}"/></td>
                    <td class="tdFormat">${payment.districtName}</td>
                    <td class="tdFormat">
                        <c:if test="${payment.state == PS_ST_CREATED }">
                            Pending Submission
                        </c:if> <c:if test="${payment.state == PS_ST_SUBMITTED }">
                        Pending Processing
                    </c:if><c:if test="${payment.state == PS_ST_SUCCESS }">
                        Processed
                    </c:if><c:if test="${payment.state == PS_ST_FAILURE }">
                        Failed
                    </c:if>
                    </td>

                </tr>
            </c:forEach>

        </table>
    </div>

</div>

</body>
<script type="text/javascript">
    window.print();
</script>

</html>