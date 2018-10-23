<%@ page import="com.mps.ibps.business.WorksheetController" %>
<%@ page import="com.mps.ibps.data.views.WorkPackage" %>
<%@ page import="com.mps.security.business.SecurityController" %>
<%@ page import="com.mps.security.data.views.User" %>
<%@ page import="com.mps.utils.PaymentScheduleStates" %>
<%@ page import="com.mps.utils.WorkPackageStates" %>
<%@ page import="java.sql.Timestamp" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.Iterator" %>
<%--
 Created by IntelliJ IDEA.
 User: marcus.achiume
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
<c:set var="decimalPlaces" value="2"/>
<c:set var="dateTimeFormat" value="MMM, d yyyy HH:mm:ss"/>
<c:set var="dateFormat" value="MMM, d yyyy"/>

<util:noCache/>

<%
    WorkPackage workPackage = new WorkPackage();
    String preparedBy = "";
    String checkedBy = "";
    String reviewedBy = "";
    String authorizedBy = "";

    Timestamp dateChecked = null;
    Timestamp dateReviewed = null;
    Timestamp dateAuthorized = null;


    try {

        long packageId = Long.valueOf(request.getParameter("packageId"));

        WorksheetController worksheetController = WorksheetController.getInstance();
        SecurityController securityController = SecurityController.getInstance();

        workPackage = worksheetController.getWorkPackageById(packageId);

        /* ArrayList<AttendanceWorksheet> worksheetCycle = worksheetController.getAttendanceWorksheetCycle(packageId);
        if(worksheetCycle != null)
        {
            Iterator<AttendanceWorksheet> cycleIterator = worksheetCycle.iterator();
            while (cycleIterator.hasNext()) {
                AttendanceWorksheet cycle = cycleIterator.next();

                if(cycle.getState() == WorksheetStates.)
            }
        }*/


        ArrayList<WorkPackage> packageCycle = worksheetController.getWorkPackageCycle(packageId);
        if (packageCycle != null) {
            Iterator<WorkPackage> cycleIterator = packageCycle.iterator();
            while (cycleIterator.hasNext()) {
                WorkPackage cycle = cycleIterator.next();

                if (cycle.getState() == WorkPackageStates.WP_ST_APPROVED) {
                    User user = securityController.getUserById(cycle.getCreatedBy(), false);
                    checkedBy = user.getUserNames();
                    dateChecked = cycle.getCreationTime();
                } else if (cycle.getState() == WorkPackageStates.WP_ST_REVIEWED) {
                    User user = securityController.getUserById(cycle.getCreatedBy(), false);
                    reviewedBy = user.getUserNames();
                    dateReviewed = cycle.getCreationTime();
                } else if (cycle.getState() == WorkPackageStates.WP_ST_AUTHORIZED) {
                    User user = securityController.getUserById(cycle.getCreatedBy(), false);
                    authorizedBy = user.getUserNames();
                    dateAuthorized = cycle.getCreationTime();
                }

            }
        }

    } catch (Exception ex) {
        ex.printStackTrace();
    }


    pageContext.setAttribute("dateChecked", dateChecked);
    pageContext.setAttribute("dateReviewed", dateReviewed);
    pageContext.setAttribute("dateAuthorized", dateAuthorized);
    pageContext.setAttribute("checkedBy", checkedBy);
    pageContext.setAttribute("reviewedBy", reviewedBy);
    pageContext.setAttribute("authorizedBy", authorizedBy);
    pageContext.setAttribute("workPackage", workPackage);
    pageContext.setAttribute("ST_CREATED", PaymentScheduleStates.PS_ST_CREATED);
    pageContext.setAttribute("ST_SUBMITTED", PaymentScheduleStates.PS_ST_SUBMITTED);
    pageContext.setAttribute("ST_PROCESSED", PaymentScheduleStates.PS_ST_SUCCESS);
%>
<html>
<head>
    <title>Payment Schedule</title>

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

    <%--<link rel="stylesheet" type="text/css" href="<c:url value="/css/applicationStyle.css"/>">--%>

    <script type="text/javascript">

        function printSchedule() {
            var printContent = document.getElementById('paymentSchedule');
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

<div id="paymentSchedule">
    <div id="scheduleMeta">
        <table>
            <tr>
                <td colspan="6" class="tblHeader" style="font-size:15px;font-weight:bolder;">Payment Schedule</td>
            </tr>
            <tr style="font-size:13px;font-weight:bold;color:#333333;">

                <td align="right">Package Name:</td>
                <td>${workPackage.packageName}</td>
                <td align="right">Start Date:</td>
                <td><fmt:formatDate value="${workPackage.startDate}" pattern="${dateFormat}"/></td>
                <td align="right">End Date:</td>
                <td><fmt:formatDate value="${workPackage.endDate}" pattern="${dateFormat}"/></td>
            </tr>
        </table>
    </div>


    <div id="scheduleDetails">
        <table class="tableFormat" width="100%">
            <tr class="tableHeader">
                <td class="tdFormat" width="150">Name</td>
                <td class="tdFormat" width="90">NRC</td>
                <td class="tdFormat" width="90">Phone #</td>
                <td class="tdFormat" width="130">District</td>
                <td class="tdFormat" width="110">Days Worked</td>
                <td class="tdFormat" width="110">Total Amount</td>
                <td class="tdFormat" width="110">Cash-out Fee</td>
                <td class="tdFormat" width="110">Total Payout Amount</td>
            </tr>

            <sql:query var="beneficiaryList">
                SELECT b.name,b.nrc,aw.phoneNumber,CONCAT(d.name,'') AS 'districtName',aw.daysWorked,aw.totalAmount
                FROM payment_schedules p
                JOIN attendance_worksheets aw ON p.worksheetId = aw.worksheetId
                JOIN beneficiaries b ON p.beneficiaryId = b.beneficiaryId
                JOIN districts d ON aw.districtId = d.districtId
                WHERE p.latest = true AND p.packageId = ?
                AND aw.latest = true and b.latest = true
                ORDER BY TRIM(b.name), b.nrc

                <sql:param value="${workPackage.packageId}"/>
            </sql:query>

            <c:set var="totalAmount" value="0.00"/>
            <c:set var="transferFeeTotal" value="0.00"/>
            <c:set var="payoutAmtTotal" value="0.00"/>

            <c:forEach items="${beneficiaryList.rows}" var="beneficiary">
                <tr>
                    <c:set var="transferFee" value="0.00"/>
                    <c:if test="${beneficiary.totalAmount <= 150}">
                        <c:set var="transferFee" value="2.50"/>
                    </c:if>
                    <c:if test="${beneficiary.totalAmount > 150 && beneficiary.totalAmount <=300 }">
                        <c:set var="transferFee" value="5.00"/>
                    </c:if>
                    <c:if test="${beneficiary.totalAmount > 300 && beneficiary.totalAmount <=600 }">
                        <c:set var="transferFee" value="10.00"/>
                    </c:if>
                    <c:if test="${beneficiary.totalAmount > 600 && beneficiary.totalAmount <=1200 }">
                        <c:set var="transferFee" value="20.00"/>
                    </c:if>
                    <c:if test="${beneficiary.totalAmount > 1200 }">
                        <c:set var="transferFee" value="30.00"/>
                    </c:if>

                    <c:set var="totalAmount" value="${totalAmount + beneficiary.totalAmount}"/>
                    <c:set var="transferFeeTotal" value="${transferFeeTotal + transferFee}"/>
                    <c:set var="payoutAmtTotal" value="${payoutAmtTotal + transferFee + beneficiary.totalAmount}"/>

                    <td class="tdFormat">${beneficiary.name}</td>
                    <td class="tdFormat">${beneficiary.nrc}</td>
                    <td class="tdFormat">${beneficiary.phoneNumber}</td>
                    <td class="tdFormat">${beneficiary.districtName}</td>
                    <td align="right" class="tdFormat"><fmt:formatNumber value="${beneficiary.daysWorked}"
                                                                         pattern="${numberFormat}"/></td>
                    <td align="right" class="tdFormat"><fmt:formatNumber value="${beneficiary.totalAmount}"
                                                                         pattern="${numberFormat}"
                                                                         minFractionDigits="${decimalPlaces}"/></td>
                    <td align="right" class="tdFormat"><fmt:formatNumber value="${transferFee}"
                                                                         pattern="${numberFormat}"
                                                                         minFractionDigits="${decimalPlaces}"/></td>
                    <td align="right" class="tdFormat"><fmt:formatNumber
                            value="${(transferFee + beneficiary.totalAmount)}"
                            pattern="${numberFormat}" minFractionDigits="${decimalPlaces}"/></td>
                </tr>
            </c:forEach>

            <tr>
                <td class="tdFormat" style="font-size:medium;font-weight:bolder;" colspan="5">GRAND TOTAL</td>

                <td align="right" class="tdFormat" style="font-size:medium;font-weight:bolder;"><fmt:formatNumber
                        value="${totalAmount}"
                        pattern="${numberFormat}" minFractionDigits="${decimalPlaces}"/></td>
                <td align="right" class="tdFormat" style="font-size:medium;font-weight:bolder;"><fmt:formatNumber
                        value="${transferFeeTotal}"
                        pattern="${numberFormat}" minFractionDigits="${decimalPlaces}"/></td>
                <td align="right" class="tdFormat" style="font-size:medium;font-weight:bolder;"><fmt:formatNumber
                        value="${payoutAmtTotal}"
                        pattern="${numberFormat}" minFractionDigits="${decimalPlaces}"/></td>
            </tr>

        </table>
    </div>

</div>


<div id="scheduleSignatures">
    <table>
        <tr>
            <td>&nbsp;</td>
            <td>&nbsp;</td>
            <td>&nbsp;</td>
            <td>&nbsp;</td>
            <td>&nbsp;</td>
        </tr>
        <tr>
            <td>Checked By</td>
            <td>${checkedBy}</td>
            <td>&nbsp;</td>
            <td>Date Checked</td>
            <td><fmt:formatDate value="${dateChecked}" pattern="${dateTimeFormat}"/></td>
            <td>Signature:</td>
            <td>_______________________</td>
        </tr>
        <tr>
            <td>&nbsp;</td>
            <td>&nbsp;</td>
            <td>&nbsp;</td>
            <td>&nbsp;</td>
            <td>&nbsp;</td>
        </tr>
        <tr>
            <td>Reviewed By</td>
            <td>${reviewedBy}</td>
            <td>&nbsp;</td>
            <td>Date Reviewed</td>
            <td><fmt:formatDate value="${dateReviewed}" pattern="${dateTimeFormat}"/></td>
            <td>Signature:</td>
            <td>_______________________</td>
        </tr>
        <tr>
            <td>&nbsp;</td>
            <td>&nbsp;</td>
            <td>&nbsp;</td>
            <td>&nbsp;</td>
            <td>&nbsp;</td>
        </tr>
        <tr>
            <td>Authorized By</td>
            <td>${authorizedBy}</td>
            <td>&nbsp;</td>
            <td>Date Authorized</td>
            <td><fmt:formatDate value="${dateAuthorized}" pattern="${dateTimeFormat}"/></td>
            <td>Signature:</td>
            <td>_______________________</td>
        </tr>
    </table>
</div>

</body>
<script type="text/javascript">
    window.print();
</script>

</html>