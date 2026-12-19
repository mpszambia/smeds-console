<%@ page import="java.util.Date" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

<head>
    <title>Bayport <%=application.getInitParameter("applicationName")%> - <c:out value="${param.loc}"/> Float Account Transactions</title>
    <script language="javascript" src="<c:url value="/javascript/ToolBarButtons.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/Alerts.js"/>"></script>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <style>.cell {
        border-bottom: 1px #bbbbbb solid;
    }</style>
    <script language="javascript">

        function menuHandler(menuItem, string) {
            var sw;
            if (menuItem.id)
                sw = menuItem.id;
            else
                sw = string;

            switch (sw) {

                case "btnClose":
                {
                    window.close();
                }
                    break;
            }
            return false;
        }
    </script>
    <%
        Date now = new Date(System.currentTimeMillis());
        pageContext.setAttribute("now", now);
    %>
</head>
<table id=toolbar cellspacing="0">
    <tr>
        <td>
            <table cellspacing="0">
                <tr onselectstart="return false;">
                    <td class="ToolBarButtons" id=btnClose onaction="menuHandler(0, 'btnClose');"><img
                            src="<c:url value="/images/icons/button_close.gif"/>" align="absmiddle">&nbsp;Close
                    </td>
                </tr>
            </table>
        </td>
    </tr>
</table>
<script type="text/javascript">
    var btn;


    btn = document.getElementById("btnClose");
    if (btn) {
        createButton(btn);
        btn.setEnabled(true);
    }

</script>
<sql:setDataSource dataSource="${ads}"/>
<body onselectstart="return false;" background="<c:url value="/images/body_white.gif"/>" text="#000000" leftmargin="0"
      topmargin="0" marginwidth="0" marginheight="0" style="cursor:default; " scroll=yes>

<sql:query var="vaultData">
    select tv.userId transactionId,availableCash,adjustmentAmount,
    adjustmentType,transactionRef,transactionTime,tv.latest, firstName, lastName
    from transfers_vault tv, users u where tv.locationId = ?
    and u.userId = tv.userId
    and u.latest = true
    <sql:param value="${param.id}"/>
</sql:query>
<div id="divList">
    <table style="table-layout:auto; padding-left:2px;" width="100%" class="tblHeader" id="ListHeader" border="0"
           cellspacing="0" cellpadding="0">
        <tr>
            <td class=cell align="left" width="20%">
                Ref#
            </td>
            <td class=cell align="left" width="7%">
                Type
            </td>
            <td class=cell align="left" width="15%">
                Amount
            </td>
            <td class=cell align="left" width="15%">
                Available
            </td>
            <td class=cell align="left" width="20%">
                Performed by
            </td>
            <td class=cell align="left" width="30%">
                Time
            </td>
        </tr>
    </table>
    <table style="table-layout:auto; padding-left:2px; padding-top:5px; " border="0" width="100%" cellspacing="0"
           cellpadding="0">
        <c:choose>
            <c:when test="${vaultData.rowCount > 0}">
                <c:forEach items="${vaultData.rows}" var="transactionList">
                    <c:set var="transactionId" value="${transactionList.transactionId}"/>
                    <c:set var="availableCash" value="${transactionList.availableCash}"/>
                    <c:set var="adjustmentAmount" value="${transactionList.adjustmentAmount}"/>
                    <c:set var="adjustmentType" value="${transactionList.adjustmentType}"/>
                    <c:set var="userId" value="${transactionList.userId}"/>
                    <c:set var="transactionRef" value="${transactionList.transactionRef}"/>
                    <c:set var="transactionTime" value="${transactionList.transactionTime}"/>
                    <c:set var="latest" value="${transactionList.latest}"/>
                    <c:set var="first" value="${transactionList.firstName}"/>
                    <c:set var="last" value="${transactionList.lastName}"/>
                    <tr height=20 ONSELECTSTART="return false;"
                        style="cursor: hand;padding-top:5px; padding-bottom:5px; ">
                        <td class=cell align="left" width="20%">
                            <c:out value="${transactionRef}"/>
                        </td>
                        <td class=cell align="left" width="7%">
                            <c:out value="${adjustmentType}"/>
                        </td>
                        <td class=cell align="left" width="15%">
                            <fmt:formatNumber value="${adjustmentAmount}"
                                              type="currency"
                                              currencySymbol="K"/>
                        </td>
                        <td align="left" width="15%" class=cell>
                            <fmt:formatNumber value="${availableCash}"
                                              type="currency"
                                              currencySymbol="K"/>
                        </td>
                        <td class=cell align="left" width="20%">
                            <c:out value="${first} ${last}"/>
                        </td>
                        <td class=cell align="left" width="15%">
                            <fmt:formatDate value="${transactionTime}"/>
                        </td>
                    </tr>
                </c:forEach>
            </c:when>
            <c:otherwise>
                <tr height=20 ONSELECTSTART="return false;" style="cursor: hand;padding-top:5px; padding-bottom:5px; ">
                    <td style="background-color:#fed8dd;" class=cell align="center" width="20%">
                        No transactions have been recorded for this location.
                    </td>
                </tr>
            </c:otherwise>
        </c:choose>
    </table>
</div>
</body>




