<%@ page import="com.mps.transfers.domain.business.interfaces.FundsControllerInterface" %>
<%@ page import="com.mps.transfers.domain.model.enums.VaultAdjustmentType" %>
<%@ page import="com.mps.transfers.domain.model.views.Vault" %>
<%@ page import="com.mps.transfers.security.web.views.User" %>
<%@ page import="com.mps.transfers.spring.SpringApplicationContext" %>
<%--
  Created by IntelliJ IDEA.
  User: david.mulenga
  Date: Feb 21, 2011
  Time: 10:02:18 AM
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
<head><title>Location Account Boxes</title></head>

<link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">

<%

    String temp = request.getParameter("vaultId");
    boolean recordExists = true;
    boolean latestRecord = true;
    Long recordId;
    long locationId = -1;
    Vault vault = null;
    if (temp == null || temp.equals("") || temp.equals("0")) {
        temp = request.getParameter("locationId");

        if (temp == null || temp.equals("")) {
            recordExists = false;
            latestRecord = false;
        } else {
            locationId = Long.valueOf(temp);
            recordExists = true;
            latestRecord = true;
        }
    } else {
        try {
            FundsControllerInterface fundsController = (FundsControllerInterface) SpringApplicationContext.getApplicationContext().getBean("fundsController");

            recordId = Long.valueOf(temp);
            vault = fundsController.getVaultById(recordId);
            recordExists = true;
            latestRecord = false;

            locationId = vault.getLocationId();
        } catch (Exception ex) {
            ex.printStackTrace();
        }

    }
    pageContext.setAttribute("recordExists", recordExists);
    pageContext.setAttribute("latestRecord", latestRecord);

    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    pageContext.setAttribute("locationId", locationId);
    pageContext.setAttribute("currentUser", currentUser);
    pageContext.setAttribute("CREDIT", VaultAdjustmentType.CREDIT);
    pageContext.setAttribute("DEBIT", VaultAdjustmentType.DEBIT);
    pageContext.setAttribute("vault", vault);

%>
<c:set var="dateFormat" value="dd MMM yyyy, HH:mm"/>
<body>
<fieldset style="width:100%;margin-left:8pt;">
    <legend>${vault.latest?"Snapshot of Account Boxes":"Account Box"}</legend>
    <table>
        <tr>
            <td colspan="2" align="center"><font size="1" face="Tahoma"><b>Consultant</b></font></td>
            <td><font size="1" face="Tahoma"><b>Balance</b></font></td>
        </tr>
        <sql:setDataSource dataSource="jdbc/ads"/>
        <c:choose>
            <c:when test="${vault.latest}">
                <sql:query var="cashBoxData">
                    SELECT u.firstName,u.lastName,tcbx.* FROM transfers_cash_box tcbx,users u
                    WHERE u.userId = tcbx.consultantId AND u.locationId = tcbx.locationId AND tcbx.locationId = ?
                    AND u.latest = true AND tcbx.latest = true AND tcbx.active=true ORDER BY transactionTime DESC;
                    <sql:param value="${locationId}"/>
                </sql:query>
            </c:when>
            <c:otherwise>
                <sql:query var="cashBoxData">
                    SELECT u.firstName,u.lastName,tcbx.* FROM transfers_cash_box tcbx,users u
                    WHERE u.userId = tcbx.consultantId AND u.locationId = tcbx.locationId AND tcbx.vaultId = ?
                    AND u.latest = true ORDER BY transactionTime DESC;
                    <sql:param value="${param.vaultId}"/>
                </sql:query>
            </c:otherwise>
        </c:choose>

        <c:forEach items="${cashBoxData.rows}" var="cashBox">
            <c:choose>
                <c:when test="${cashBox.availableCash == 0}">
                    <c:set var="fractions" value="2"/>
                </c:when>
                <c:otherwise>
                    <c:set var="fractions" value="0"/>
                </c:otherwise>
            </c:choose>
            <tr>
                <td><font size="1" face="Tahoma"><c:out value="${cashBox.firstName}"/></font></td>
                <td><font size="1" face="Tahoma"><c:out value="${cashBox.lastName}"/></font></td>
                <td><font size="1" face="Tahoma">K <fmt:formatNumber type="currency"
                                                                     currencySymbol="K"
                                                                     value="${cashBox.availableCash}"/></font></td>
            </tr>
        </c:forEach>

    </table>
</fieldset>

</body>
</html>