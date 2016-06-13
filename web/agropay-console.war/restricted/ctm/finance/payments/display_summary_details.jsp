<%@ page import="com.mps.transfers.domain.model.persistence.DatabaseConnector" %>
<%@ page import="com.mps.transfers.security.web.views.User" %>
<%@ page import="org.hibernate.Session" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.sql.Statement" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%--
  Mobile Payment Solutions.
  User: marcus
  Date: Feb 10, 2010
  Time: 6:43:20 PM
  Purpose: 
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="util" uri="mps-util" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%--<%@ taglib prefix="dt" uri="http://jakarta.apache.org/taglibs/datetime-1.0" %>--%>
<util:noCache/>
<html>
<head><title>Cash-Up Summary Details</title>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/scripts.js"/>"></script>
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/NumberToWords.js"/>"></script>
    <script type="text/javascript" language="javascript"
            src="<c:url value="/javascript/gen_Validatorv31.js"/>"></script>
    <style type="text/javascript">
        BODY {
            border: 0;
            margin: 0;
            cursor: default;
        }
    </style>
    <script type="text/javascript">
        function alternateFigure() {
            document.getElementById("actualBalance").className = "textfield_effect";
            document.getElementById("actualBalance").disabled = false;
            document.getElementById("alternateButton").disabled = true;
        }

        function reloadParent() {
            /**
             * parent is sub_recon.jsp
             */
            parent.reloadContent();
        }

    </script>
</head>
<c:set var="dateFormat" value="HH:mm, dd MMM yyyy"/>
<c:set var="alternate" value="false"/>
<c:set var="buttonTitle" value=" Confirm ${param.summaryTitle} total"/>
<%
    Session hbmSession = null;
    Connection connection = null;
    Statement statement = null;
    ResultSet resultSet = null;

    User currentUser = (User) session.getAttribute(User.SessionAttributeName);

    String summaryType = "";
    Boolean previousItemConfirmed = false;
    summaryType = request.getParameter("summaryType");
    String sqlQuery = "SELECT COUNT(*) AS summaryCount FROM transfers_eod_reconciliations ";

    SimpleDateFormat dateFormat = new SimpleDateFormat("yyyy-MM-dd");
    try {

        connection = DatabaseConnector.getConnection();

        if (summaryType.equalsIgnoreCase("OPENING-BALANCE"))
            previousItemConfirmed = true;
        else if (summaryType.equalsIgnoreCase("TRANSFERS-IN")) {
            String constraints = "WHERE locationId = " + currentUser.getLocation().getLocationId() + " " +
                    "AND cash_classification = 'OPENING-BALANCE' " +
                    "AND DATE(creationTime) = '" + dateFormat.format(System.currentTimeMillis()) + "'; ";
            sqlQuery += constraints;

        } else if (summaryType.equalsIgnoreCase("CASH-IN")) {
            String constraints = "WHERE locationId = " + currentUser.getLocation().getLocationId() + " " +
                    "AND cash_classification = 'TRANSFERS-IN' " +
                    "AND DATE(creationTime) = '" + dateFormat.format(System.currentTimeMillis()) + "'; ";
            sqlQuery += constraints;
        } else if (summaryType.equalsIgnoreCase("CASH-OUT")) {
            String constraints = "WHERE locationId = " + currentUser.getLocation().getLocationId() + " " +
                    "AND cash_classification = 'CASH-IN' " +
                    "AND DATE(creationTime) = '" + dateFormat.format(System.currentTimeMillis()) + "'; ";
            sqlQuery += constraints;
        } else if (summaryType.equalsIgnoreCase("REVERSALS")) {
            String constraints = "WHERE locationId = " + currentUser.getLocation().getLocationId() + " " +
                    "AND cash_classification = 'CASH-OUT' " +
                    "AND DATE(creationTime) = '" + dateFormat.format(System.currentTimeMillis()) + "'; ";
            sqlQuery += constraints;
        } else if (summaryType.equalsIgnoreCase("TRANSFERS-OUT")) {
            String constraints = "WHERE locationId = " + currentUser.getLocation().getLocationId() + " " +
                    "AND cash_classification = 'REVERSALS' " +
                    "AND DATE(creationTime) = '" + dateFormat.format(System.currentTimeMillis()) + "'; ";
            sqlQuery += constraints;
        } else if (summaryType.equalsIgnoreCase("CANCELLATION")) {
            String constraints = "WHERE locationId = " + currentUser.getLocation().getLocationId() + " " +
                    "AND cash_classification = 'TRANSFERS-OUT' " +
                    "AND DATE(creationTime) = '" + dateFormat.format(System.currentTimeMillis()) + "'; ";
            sqlQuery += constraints;
        } else if (summaryType.equalsIgnoreCase("CLOSING-BALANCE")) {
            String constraints = "WHERE locationId = " + currentUser.getLocation().getLocationId() + " " +
                    "AND cash_classification = 'CANCELLATION' " +
                    "AND DATE(creationTime) = '" + dateFormat.format(System.currentTimeMillis()) + "'; ";
            sqlQuery += constraints;
        }
        // Execute the query
        statement = connection.createStatement();
        resultSet = statement.executeQuery(sqlQuery);

        while (resultSet.next()) {
            int summaryCount = resultSet.getInt("summaryCount");
            if (summaryCount == 1) {
                previousItemConfirmed = true;
            }
        }
    } catch (Exception ex) {
        ex.printStackTrace();
    } finally {

        try {
            if (resultSet != null)
                resultSet.close();
            if (statement != null)
                statement.close();
            if (connection != null)
                connection.close();


        } catch (SQLException sqe) {
            sqe.printStackTrace();
        }

    }


    pageContext.setAttribute("locationId", currentUser.getLocation().getLocationId());
    pageContext.setAttribute("currentUser", currentUser);
    pageContext.setAttribute("previousItemConfirmed", previousItemConfirmed);
%>
<body>
<%--we need to get the summary value of the reporting, as well as the number of transferValueses that gave us that total--%>
<sql:setDataSource dataSource="jdbc/ads"/>
<c:choose>
    <c:when test="${currentUser.currentRole.centralRole}">
        <c:set var="locationConstraint" value=""/>
    </c:when>
    <c:otherwise>
        <c:set var="locationConstraint" value="and tv.locationId = ${locationId}"/>
    </c:otherwise>
</c:choose>
<c:choose>
    <%--the user a branch manager in this case, so restrict to branch--%>
    <c:when test="${param.summaryType == 'CASH-IN'}">
        <c:set var="transferCountQuery"
               value="select count(distinct(tv.transactionReference)) as 'recordCount'
				from transfers_vault tv, transfers tr
				where adjustmentType = 'CR'
				and tr.transferId = tv.transferId
				and tv.transactionReference <> 'TRANSFER-IN'
				${locationConstraint}
				and DATE(tv.transactionTime) = '${param.summaryDate}'"/>
        <c:set var="display" value="block"/>
    </c:when>
    <c:when test="${param.summaryType == 'CASH-OUT'}">
        <c:set var="transferCountQuery"
               value="select count(distinct(tv.transactionReference)) as 'recordCount'
				from transfers_vault tv, transfers tr
				where adjustmentType = 'DR'
				and tr.transferId = tv.transferId
				and tv.transactionReference <> 'TRANSFER-OUT'
				${locationConstraint}
				and DATE(tv.transactionTime) = '${param.summaryDate}'
				and tr.reversal = false"/>
        <c:set var="display" value="block"/>
    </c:when>
    <c:when test="${param.summaryType == 'CLOSING-BALANCE'}">
        <c:set var="transferCountQuery"
               value="select count(*) as 'recordCount'
				from transfers_vault tv
				where tv.transactionReference = 'CLOSING-BALANCE'
				${locationConstraint}
				and DATE(tv.transactionTime) = '${param.summaryDate}'"/>
        <c:set var="display" value="none"/>
        <c:set var="alternate" value="true"/>
    </c:when>
    <c:when test="${param.summaryType == 'OPENING-BALANCE'}">
        <c:set var="transferCountQuery"
               value="select count(*) as 'recordCount'
				from transfers_vault tv
				where tv.transactionReference = 'OPENING-BALANCE'
				${locationConstraint}
				and DATE(tv.transactionTime) = '${param.summaryDate}'"/>
        <c:set var="display" value="none"/>
    </c:when>
    <c:when test="${param.summaryType == 'REVERSALS'}">
        <c:set var="transferCountQuery"
               value="select count(tv.transactionReference) as 'recordCount'
				from transfers tr, transfers_vault tv
				where reversal = true
				and tr.transferId = tv.transferId
				${locationConstraint}
				and DATE(creationTime) = '${param.summaryDate}'"/>
        <c:set var="display" value="block"/>
    </c:when>
    <c:when test="${param.summaryType == 'CANCELLATION'}">
        <c:set var="transferCountQuery"
               value="select count(tv.transactionReference) as 'recordCount'
				from transfers_vault tv
				where tv.adjustmentNotes = 'TRANSFER CANCELLATION'
				${locationConstraint}
				and DATE(tv.transactionTime) = '${param.summaryDate}'"/>
        <c:set var="display" value="block"/>
    </c:when>
    <c:when test="${param.summaryType == 'TRANSFERS-IN'}">
        <c:set var="transferCountQuery"
               value="select
				count(tv.transactionReference) as 'recordCount'
				from transfers_vault tv
				where tv.adjustmentType = 'CR'
				and tv.transactionReference = 'TRANSFER-IN'
				${locationConstraint}
				and DATE(tv.transactionTime) = '${param.summaryDate}'"/>
        <c:set var="display" value="block"/>
    </c:when>
    <c:when test="${param.summaryType == 'TRANSFERS-OUT'}">
        <c:set var="transferCountQuery"
               value="select
				count(tv.transactionReference) as 'recordCount'
				from transfers_vault tv
				where tv.adjustmentType = 'DR'
				and tv.transactionReference = 'TRANSFER-OUT'
				${locationConstraint}				
				and DATE(tv.transactionTime) = '${param.summaryDate}'"/>
        <c:set var="display" value="block"/>
    </c:when>
</c:choose>
<sql:query var="transferCountData">
    ${transferCountQuery}
</sql:query>
<c:forEach items="${transferCountData.rows}" var="count">
    <c:set var="rowCount" value="${count.recordCount}"/>
</c:forEach>
<%--now determine if this has been confirmed and that the day is present--%>
<sql:query var="reconciledQuery">
    select count(*) as recordCount from transfers_eod_reconciliations
    where cash_classification = ?
    and eod_date = '${param.summaryDate}'
    and locationId = ?
    <sql:param value="${param.summaryType}"/>
    <sql:param value="${locationId}"/>
</sql:query>
<c:forEach items="${reconciledQuery.rows}" var="rCount">
    <c:set var="reconciledCount" value="${rCount.recordCount}"/>
</c:forEach>
<form action="saveReconciliation.jsp" name="form1">
    <input type="hidden" name="summaryAmount" value="${param.summaryAmount}"/>
    <input type="hidden" name="summaryTitle" value="${param.summaryTitle}"/>
    <input type="hidden" name="summaryType" value="${param.summaryType}"/>
    <input type="hidden" name="summaryDate" value="${param.summaryDate}"/>
    <input type="hidden" name="isClosingBalance" value="${alternate}"/>
    <br>
    <fieldset style="width:400px;margin-left:8pt;">
        <legend>${param.summaryTitle} Summary</legend>
        <c:set var="amount" value="${param.summaryAmount}"/>
        <c:set var="fractions" value="0"/>
        <c:if test="${amount == '0.00' || amount == '0'}">
            <c:set var="fractions" value="2"/>
        </c:if>
        <br>
        <table>
            <tr>
                <c:choose>
                    <c:when test="${reconciledCount<1}">
                        <td align="left">
                            <label><font size="1" face="Tahoma"><b>Expected total</b>:&nbsp;<fmt:formatNumber
                                    value="${amount}" type="currency"
                                    currencySymbol="K"/> </font></label>
                            <input type="hidden" name="expectedAmount" value="${amount}"/>
                            <hr width="100%" size="1" style="color:green;" align="left">
                        </td>
                    </c:when>
                    <c:otherwise>
                        <td align="left">
                            <label><font size="1" face="Tahoma"><b>Confirmed total</b>:&nbsp;<fmt:formatNumber
                                    value="${amount}" type="currency"
                                    currencySymbol="K"/></font></label>
                            <hr width="100%" size="1" style="color:green;" align="left">
                        </td>
                    </c:otherwise>
                </c:choose>
            </tr>
            <tr>
                <td align="left">
                    <span id="transactionCount"><label><font size="1" face="Tahoma"><b>Transaction
                        count</b>:&nbsp;<fmt:formatNumber value="${rowCount}"/></font></label></span>
                </td>
            </tr>
            <c:if test="${alternate && reconciledCount<1 }">
                <c:set var="buttonTitle" value="Submit Closing Balance"/>
                <tr>
                    <td align="left">
                        <label><font size="1" face="Tahoma"><b>${param.summaryTitle} Actual
                            Total</b>:&nbsp;K</font></label>
                        <input tabindex="1" size="40" onkeyup="update('amountWords','actualBalance' );"
                               onblur="this.value=formatCurrency(this.value);" onkeypress="return ensureNumeric(this);"
                               type="text" name="actualBalance" id="actualBalance" class="textfield_effect"/>
                    </td>
                </tr>
                <tr>
                    <td valign="top" align="right">
                        <label><font size="1" face="Tahoma">In words</font></label>
                        <textarea tabindex="-1" style="background-color:gainsboro;" class="textarea_effect"
                                  readonly="true" rows="3" cols="45" name="amountWords" id="amountWords"></textarea>
                    </td>
                </tr>
                <tr>
                    <td align="right">
                        <textarea tabindex="2" class="textarea_effect" rows="5" cols="80" name="notes"
                                  id="notes"></textarea>
                    </td>
                </tr>
            </c:if>
        </table>
    </fieldset>
    <c:set var="state" value=""/>
    <c:if test="${reconciledCount<1}">
        <table>
            <tr>
                <td align="left">
                    &nbsp;&nbsp;<input type="submit" id="btnConfirm" value="${buttonTitle}" class="btn" disabled
                                       onmouseover="this.className='btn btnhov';" onmouseout="this.className='btn';"
                        />
                </td>
            </tr>
        </table>
    </c:if>
</form>
</body>
<script type="text/javascript">
    var transactionCountField = document.getElementById("transactionCount");
    transactionCountField.style.display = '${display}';

    btn = document.getElementById('btnConfirm');

    if (${previousItemConfirmed} &&
    ( btn != null)
    )
    document.form1.btnConfirm.disabled = false;

    <c:if test="${alternate && reconciledCount < 1}">
    var frmvalidator = new Validator("form1");
    var title = '${param.summaryTitle}';
    frmvalidator.addValidation("actualBalance", "req", "Please enter the " + title);
    </c:if>
</script>
</html>