<%@ page import="com.mps.transfers.domain.model.views.Vault" %>
<%@ page import="com.mps.transfers.security.web.views.User" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.Date" %>
<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="util" uri="mps-util" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="html" uri="mps-html" %>
<%@ taglib prefix="cookie" uri="mps-cookie" %>
<util:noCache/>
<c:set var="moduleName" value="${param.module}" scope="page"/>
<c:set var="searching" value="${!empty param.search || !empty param.filterState}"/>

<%-- Now we check for the parameter position which indicates which record number in the result we should
     start displaying. If we don't find a value, we start at 0 --%>

<c:set var="position" value="0"/>
<%-- TODO: Need to update the value of canDelete dynamically to 0 if the user can't delete users or 1 if they can --%>
<c:set var="limit" value="20"/>
<html>
<head>
    <title><c:out value="${moduleName}"/></title>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <script language="javascript" type="text/javascript" src="<c:url value="/javascript/ToolBarButtons.js"/>"></script>
    <style type="text/css">
        .nameoff {
            margin: 0;
            background: #DBE9E9;
            border-left: 0 gray solid;
            border-right: 0 gray solid;
            border-bottom: 0 gray solid;
            border-top: 0 gray solid;
            cursor: hand;
        }

        .nameon {
            margin: 0;
            background: #9CBEE7;
            border-left: 0 gray solid;
            border-right: 0 gray solid;
            border-bottom: 0 gray solid;
            border-top: 0 gray solid;
            cursor: hand;
        }

        .tableoff {
            padding: 0;
            background: #F7F7F7;
            border: 0;
            border-left: 1pt white solid;
            border-right: 1pt white solid;
            border-bottom: 1pt white solid;
            border-top: 1pt white solid;
        }

        .tableon {
            padding: 0;
            background: #F7F7F7;
            border-left: 1pt #9CBEE7 solid;
            border-right: 1pt #9CBEE7 solid;
            border-bottom: 1pt #9CBEE7 solid;
            border-top: 1pt #9CBEE7 solid;
        }

        .searchbar {
            border-left: 1px white solid;
            border-right: 1px black solid;
            border-top: 1px white solid;
            border-bottom: 1px black solid;
            background-color: #E1F0F5;
        }

        .cancellation_off {
            margin: 0;
            background: #ded7de;
            border-left: 0 gray solid;
            border-right: 0 gray solid;
            border-bottom: 0 gray solid;
            border-top: 0 gray solid;
            cursor: hand;
        }

        .cancellation_on {
            margin: 0;
            background: #cccccc;
            border-left: 0 #beb8b8;
            border-right: 0 #beb8b8;
            border-bottom: 0 #beb8b8;
            border-top: 0 #beb8b8;
            cursor: hand;
        }

        .cancellation_tableoff {
            padding: 0;
            background: #f9f2f9;
            border: 0;
            border-left: 1pt white solid;
            border-right: 1pt white solid;
            border-bottom: 1pt white solid;
            border-top: 1pt white solid;
        }

        .cancellation_tableon {
            padding: 0;
            background: #f9f2f9;
            border-left: 1pt #beb8b8 solid;
            border-right: 1pt #beb8b8 solid;
            border-bottom: 1pt #beb8b8 solid;
            border-top: 1pt #beb8b8 solid;
        }

        .searchbar {
            border-left: 1px white solid;
            border-right: 1px black solid;
            border-top: 1px white solid;
            border-bottom: 1px black solid;
            background-color: #fbe2fa;
        }

    </style>
    <script language="javascript" type="text/javascript">
        var lastel = null;
        var displayedRecords = new Array();
        var recordCount = 0;

        /******************************************/
        function getTable(el) {
            temp = el;
            while ((temp != null)) {
                if (temp.tagName == "TABLE")
                    el = temp;
                temp = temp.parentElement;
            }
            return el;
        }

        /******************************************/
        function getReal(el) {
            temp = el;
            while ((temp != null) && (temp.tagName != "TABLE")) {
                if (temp.tagName == "TD")
                    el = temp;
                temp = temp.parentElement;
            }
            return el;
        }

        /******************************************/
        function pick(selected) {
            var el = document.getElementById(selected);
            if (lastel != null) {
                if (lastel == el)
                    return false;
                getReal(lastel).className = "nameoff";
                getTable(lastel).className = "tableoff";
            }
            lastel = el;

            getReal(el).className = "nameon";
            getTable(el).className = "tableon";

        }


        var loadedfully = false;

        /******************************************/
        function fResize() {
            if (loadedfully) {
                var w = document.body.clientWidth;
                var h = document.body.clientHeight;

                var iBodyHeight = (h - 28);
                var iBodyWidth = (w);
                if (document.getElementById("divFooter")) {
                    document.getElementById("divFooter").style.display = "block";

                    if (h > 0) {
                        document.getElementById("divBody").style.height = iBodyHeight;
                        document.getElementById("divBody").style.width = iBodyWidth;
                    }
                }
            }
        }
    </script>
</head>
    <%
    User currentUser = (User)session.getAttribute(User.SessionAttributeName);
    Date date = new Date();
	String DATE_FORMAT = "yyyy-MM-dd";
    SimpleDateFormat sdf = new SimpleDateFormat(DATE_FORMAT);
	String today = sdf.format(date.getTime());

    pageContext.setAttribute("currentUser",currentUser);    
    pageContext.setAttribute("today",today);
    pageContext.setAttribute("locationId",currentUser.getLocation().getLocationId());

    pageContext.setAttribute("CREDIT",Vault.CREDIT);
    pageContext.setAttribute("DEBIT",Vault.DEBIT);

%>
<body background="<c:url value="/images/body_fill.gif"/>" style="cursor:default; margin:0;background-color:#ffffff"
      scroll="no">
<sql:setDataSource dataSource="jdbc/ads"/>
<c:set var="dateFormat" value="yyyy-MM-dd"/>
<c:set var="runDate" value="${today}"/>
<c:if test="${! empty param.runDate}">
    <c:set var="runDate" value="${param.runDate}"/>
</c:if>
<form id=frmSearch action="<c:url value="sub_list_payments.jsp"/>" method="post" target="_self">
    <input id=search type="hidden" name="search">
    <input id="searchMode" type="hidden" name="searchMode">
    <input id="searchCriteria" type="hidden" name="searchCriteria">
    <input id="filterState" type="hidden" name="filterState" value="-1">
</form>
<c:set var="locationConstraint" value="and tv.locationId = ${locationId}"/>
<c:set var="location" value="${currentUser.location.locationName}"/>
<sql:query var="availableCashQuery">
select tv.availableCash as 'AvailableCash',
l.locationName from transfers_vault tv, locations l
where l.locationId = tv.locationId
and tv.latest = true
and l.active = true
and DATE(tv.transactionTime) = '${runDate}'
    ${locationConstraint}
</sql:query>
<sql:query var="openingBalanceQuery">
select tv.availableCash as 'OpeningBalance',
l.locationName as 'LOCATION',
tv.transactionTime
from transfers_vault tv, locations l
where tv.transactionReference = 'OPENING-BALANCE'
and l.locationId = tv.locationId
and l.active = true
and DATE(tv.transactionTime) = '${runDate}'
    ${locationConstraint}
</sql:query>

<sql:query var="cashInQuery">
select sum(adjustmentAmount) as 'CashInTotal'
from transfers_vault tv, transfers tr
where adjustmentType = 'CR'
and tr.transferId = tv.transferId
and tv.transfernumber <> 'TRANSFER-IN'
and DATE(tv.transactionTime) = '${runDate}'
    ${locationConstraint}
</sql:query>
<sql:query var="cashOutQuery">
select sum(adjustmentAmount) as 'CashOutTotal'
from transfers_vault tv, transfers tr
where adjustmentType = 'DR'
and tr.transferId = tv.transferId
and tv.transfernumber <> 'TRANSFER-OUT'
and DATE(tv.transactionTime) = '${runDate}'
and tr.reversal = false
    ${locationConstraint}
</sql:query>
<sql:query var="closingBalanceQuery">
select tv.availableCash as 'ClosingBalance',
l.locationName, tv.adjustmentAmount from transfers_vault tv, locations l
where tv.transactionReference = 'CLOSING-BALANCE'
and l.locationId = tv.locationId
and l.active = true
and DATE(tv.transactionTime) = '${runDate}'
    ${locationConstraint}
</sql:query>


<sql:query var="reversalsQuery">
select sum(payoutAmt) as 'reversals'
from transfers tr, transfers_vault tv
where reversal = true
and tr.transferId = tv.transferId
and DATE(creationTime) = '${runDate}'
    ${locationConstraint}
</sql:query>
<sql:query var="transferInQuery">
select
sum(adjustmentAmount) as 'vaultIn'
from transfers_vault tv
where tv.adjustmentType = 'CR'
and tv.transfernumber = 'TRANSFER-IN'
and DATE(tv.transactionTime) = '${runDate}'
    ${locationConstraint}
</sql:query>
<sql:query var="transferOutQuery">
select
sum(adjustmentAmount) as 'vaultOut'
from transfers_vault tv
where tv.adjustmentType = 'DR'
and tv.transfernumber = 'TRANSFER-OUT'
and DATE(tv.transactionTime) = '${runDate}'
    ${locationConstraint}
</sql:query>
<sql:query var="closingBalanceEODQuery">
select * from transfers_eod_reconciliations tv, locations l where
cash_classification = 'CLOSING-BALANCE'
and eod_date = '${runDate}'
    ${locationConstraint}
</sql:query>
<form action="" name="form1">
    <table class="tblHeader" width="100%" id="ListHeader" border="0" cellspacing="0" cellpadding="0">
        <tr class="tblHeader">
            <td align="left"><b>${location} Summary</td>
        </tr>
    </table>
    <div id="divBody" style="position:static; overflow:auto; height:0; width:100%; border: 0; margin: 0;">
        <c:forEach items="${openingBalanceQuery.rows}" var="openingBalanceData">
            <c:set var="OpeningBalance" value="${openingBalanceData.OpeningBalance}"/>
            <c:set var="fractions" value="0"/>
        </c:forEach>
        <c:if test="${empty OpeningBalance || OpeningBalance<1}">
            <c:set var="OpeningBalance" value="0.00"/>
            <c:set var="fractions" value="2"/>
        </c:if>
        <table class="tableoff" align="center" width="100%" cellspacing="1" cellpadding="0" border="0">
            <tr>
                <td>
                    <table width="100%" border="0" cellspacing="0" cellpadding="0">
                        <tr id="OPENING-BALANCE" title="click to view this figure" align="left" class="nameoff"
                            onclick="displayTotals('OPENING-BALANCE','${OpeningBalance}');">
                            <td width="100%" colspan="2">
                                <b>Opening Balance</b>
                            </td>
                        </tr>
                        <tr style="background:#ffffff;">
                            <td width="50%">
                                &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Amount:
                            </td>
                            <td align="right" width="50%">
                                &nbsp;<fmt:formatNumber
                                    type="currency"
                                    currencySymbol="K" value="${OpeningBalance}"/>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
        <c:forEach items="${transferInQuery.rows}" var="vaultInData">
            <c:set var="VaultIn" value="${vaultInData.vaultIn}"/>
            <c:set var="fractions" value="0"/>
        </c:forEach>
        <c:if test="${empty VaultIn}">
            <c:set var="VaultIn" value="0.00"/>
            <c:set var="fractions" value="2"/>
        </c:if>
        <br>
        <table class="tableoff" align="center" width="100%" cellspacing="1" cellpadding="0" border="0">
            <tr>
                <td>
                    <table width="100%" border="0" cellspacing="0" cellpadding="0">
                        <tr id="TRANSFERS-IN" title="click to view this figure" align="left" class="nameoff"
                            onclick="displayTotals('TRANSFERS-IN','${VaultIn}');">
                            <td width="90%" colspan="2">
                                <b>Transfers-In</b>
                            </td>
                        </tr>
                        <tr style="background:#ffffff;">
                            <td width="50%">
                                &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Amount:
                            </td>
                            <td align="right" width="50%">
                                &nbsp;<fmt:formatNumber type="currency"
                                                        currencySymbol="K"
                                                        value="${VaultIn}"/>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
        <c:forEach items="${cashInQuery.rows}" var="cashInData">
            <c:set var="CashInTotal" value="${cashInData.CashInTotal}"/>
            <c:set var="fractions" value="0"/>
        </c:forEach>
        <c:if test="${empty CashInTotal}">
            <c:set var="CashInTotal" value="0.00"/>
            <c:set var="fractions" value="2"/>
        </c:if>
        <br>
        <table class="tableoff" align="center" width="100%" cellspacing="1" cellpadding="0" border="0">
            <tr>
                <td>
                    <table width="100%" border="0" cellspacing="0" cellpadding="0">
                        <tr id="CASH-IN" title="click to view this figure" align="left" class="nameoff"
                            onclick="displayTotals('CASH-IN','${CashInTotal}');">
                            <td width="90%" colspan="2">
                                <b>Client Cash-In</b>
                            </td>
                        </tr>
                        <tr style="background:#ffffff;">
                            <td width="50%">
                                &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Amount:
                            </td>
                            <td align="right" width="50%">
                                &nbsp;K<fmt:formatNumber minFractionDigits="${fractions}" value="${CashInTotal}"/>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
        <c:forEach items="${cashOutQuery.rows}" var="cashOutData">
            <c:set var="CashOutTotal" value="${cashOutData.CashOutTotal}"/>
            <c:set var="fractions" value="0"/>
        </c:forEach>
        <c:if test="${empty CashOutTotal}">
            <c:set var="CashOutTotal" value="0.00"/>
            <c:set var="fractions" value="2"/>
        </c:if>
        <br>
        <table class="tableoff" align="center" width="100%" cellspacing="1" cellpadding="0" border="0">
            <tr>
                <td>
                    <table width="100%" border="0" cellspacing="0" cellpadding="0">
                        <tr id="CASH-OUT" title="click to view this figure" align="left" class="nameoff"
                            onclick="displayTotals('CASH-OUT','${CashOutTotal}');">
                            <td width="90%" colspan="2">
                                <b>Client Cash-Out</b>
                            </td>
                        </tr>
                        <tr style="background:#ffffff;">
                            <td width="50%">
                                &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Amount:
                            </td>
                            <td align="left" width="50%">
                                &nbsp;-K<fmt:formatNumber minFractionDigits="${fractions}" value="${CashOutTotal}"/>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
        <c:forEach items="${reversalsQuery.rows}" var="reversalsData">
            <c:set var="ReversalsTotal" value="${reversalsData.reversals}"/>
            <c:set var="fractions" value="0"/>
        </c:forEach>
        <c:if test="${empty ReversalsTotal}">
            <c:set var="ReversalsTotal" value="0.00"/>
            <c:set var="fractions" value="2"/>
        </c:if>
        <br>
        <table class="tableoff" align="center" width="100%" cellspacing="1" cellpadding="0" border="0">
            <tr>
                <td>
                    <table width="100%" border="0" cellspacing="0" cellpadding="0">
                        <tr id="REVERSALS" title="click to view this figure" align="left" class="nameoff"
                            onclick="displayTotals('REVERSALS','${ReversalsTotal}');">
                            <td width="90%" colspan="2">
                                <b>Reversals</b>
                            </td>
                        </tr>
                        <tr style="background:#ffffff;">
                            <td width="50%">
                                &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Amount:
                            </td>
                            <td align="left" width="50%">
                                &nbsp;-K<fmt:formatNumber minFractionDigits="${fractions}" value="${ReversalsTotal}"/>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
        <c:forEach items="${transferOutQuery.rows}" var="vaultOutData">
            <c:set var="VaultOut" value="${vaultOutData.vaultOut}"/>
            <c:set var="fractions" value="0"/>
        </c:forEach>
        <c:if test="${empty VaultOut}">
            <c:set var="VaultOut" value="0.00"/>
            <c:set var="fractions" value="2"/>
        </c:if>
        <br>
        <table class="tableoff" align="center" width="100%" cellspacing="1" cellpadding="0" border="0">
            <tr>
                <td>
                    <table width="100%" border="0" cellspacing="0" cellpadding="0">
                        <tr id="TRANSFERS-OUT" title="click to view this figure" align="left" class="nameoff"
                            onclick="displayTotals('TRANSFERS-OUT','${VaultOut}');">
                            <td width="90%" colspan="2">
                                <b>Transfers-Out</b>
                            </td>
                        </tr>
                        <tr style="background:#ffffff;">
                            <td width="50%">
                                &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Amount:
                            </td>
                            <td width="50%">
                                &nbsp;-K<fmt:formatNumber minFractionDigits="${fractions}" value="${VaultOut}"/>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
        <c:forEach items="${closingBalanceQuery.rows}" var="closingBalanceData">
            <c:set var="ClosingBalance" value="${closingBalanceData.ClosingBalance}"/>
            <c:set var="closingDifference" value="${closingBalanceData.adjustmentAmount}"/>
            <c:set var="fractions" value="0"/>
        </c:forEach>
        <c:forEach items="${closingBalanceEODQuery.rows}" var="closingBalanceEODData">
            <c:set var="confirmedAmount" value="${closingBalanceEODData.cash_actual_amount}"/>
            <c:set var="eodAmount" value="${closingBalanceEODData.eod_total_amount}"/>
            <c:set var="fractions" value="0"/>
        </c:forEach>
        <c:forEach items="${availableCashQuery.rows}" var="availableCashData">
            <c:set var="AvailableCash" value="${availableCashData.AvailableCash}"/>
            <c:set var="fractions" value="0"/>
        </c:forEach>
        <c:if test="${empty AvailableCash || AvailableCash<1}">
            <c:set var="AvailableCash" value="0.00"/>
            <c:set var="fractions" value="2"/>
        </c:if>
        <br>
        <table class="tableoff" align="center" width="100%" cellspacing="1" cellpadding="0" border="0">
            <tr>
                <td>
                    <table width="100%" border="0" cellspacing="0" cellpadding="0">
                        <tr id="CLOSING-BALANCE" title="click to view this figure" align="left" class="nameoff"
                            onclick="displayTotals('CLOSING-BALANCE','${AvailableCash}');">
                            <td width="90%" colspan="2">
                                <b>Closing Balance</b>
                            </td>
                        </tr>
                        <tr bgcolor="#FFFFFF">
                            <td width="50%">
                                &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Expected:
                            </td>
                            <c:choose>
                                <c:when test="${empty eodAmount}">
                                    <c:set var="eodAmount" value="${AvailableCash}"/>
                                </c:when>
                            </c:choose>
                            <td align="right" width="50%">
                                &nbsp;K<fmt:formatNumber minFractionDigits="${fractions}" value="${eodAmount}"/>
                            </td>
                        </tr>
                        <c:if test="${! empty confirmedAmount }">
                            <tr bgcolor="#FFFFFF">
                                <td width="50%">
                                    &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Confirmed:
                                </td>
                                <td align="right" width="50%">
                                    &nbsp;K<fmt:formatNumber value="${confirmedAmount}"/>
                                </td>
                            </tr>
                        </c:if>
                        <c:if test="${! empty confirmedAmount }">
                            <c:choose>
                                <c:when test="${closingDifference<0}">
                                    <tr style="background-color:#ffabab;">
                                </c:when>
                                <c:when test="${closingDifference>0}">
                                    <tr style="background-color:#c7fab3;">
                                </c:when>
                                <c:otherwise>
                                    <tr style="background-color:#ffffff;">
                                </c:otherwise>
                            </c:choose>
                            <td width="50%">
                                &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Adjustment:
                            </td>
                            <c:set var="digits" value="0"/>
                            <c:if test="${closingDifference==0}">
                                <c:set var="digits" value="2"/>
                            </c:if>
                            <td align="right" width="50%">
                                &nbsp;K<fmt:formatNumber minFractionDigits="${digits}" value="${closingDifference}"/>
                            </td>
                            </tr>
                        </c:if>
                    </table>
                </td>
            </tr>
        </table>
    </div>
    <div id="divFooter" height="25" style="display:none;width:100%">
        <table width="100%" height="1" border="0" cellspacing="0" cellpadding="0" style="border-top:1px gray solid">
            <tr>
                <td>
                    <table id=toolbar cellspacing="0" width="100%">
                        <tr>
                            <td align="center">
                                <table cellspacing="0" width="100%">
                                    <tr>
                                        <td width="8" height="25" class="ToolBarButtons"></td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
    </div>
</form>

<script>
    loadedfully = true;
    fResize();

    /**
     *
     * @param type
     */
    function displayTotals(type, amount) {
        pick(type);
        var summaryTitle = '';
        var summaryDate = '${runDate}';
        if (type == 'CASH-IN') {
            summaryTitle = 'Cash-In';
        } else if (type == 'CASH-OUT') {
            summaryTitle = 'Cash-Out';
        } else if (type == 'CLOSING-BALANCE') {
            summaryTitle = 'Closing Balance';
        } else if (type == 'OPENING-BALANCE') {
            summaryTitle = 'Opening Balance';
        } else if (type == 'REVERSALS') {
            summaryTitle = 'Reversals';
        } else if (type == 'TRANSFERS-IN') {
            summaryTitle = 'Transfers-In';
        } else if (type == 'TRANSFERS-OUT') {
            summaryTitle = 'Transfers-Out';
        }
        parent.document.frames['iframe2'].document.location = 'display_summary_details.jsp?summaryAmount=' + amount + '&summaryType=' + type + '&summaryDate=' + summaryDate + '&summaryTitle=' + summaryTitle;
    }


    function filterRecords() {
        var filterList = document.getElementById("filterList");
        var selectedText = filterList[filterList.selectedIndex].text;
        document.getElementById("filterState").value = filterList.value;
        parent.document.getElementById("listFilterState").value = filterList.value;
        document.getElementById("searchMode").value = '4';
        document.getElementById("searchCriteria").value = selectedText;
        parent.document.getElementById("searchCriteria").value = selectedText;
        document.getElementById('frmSearch').submit();
    }

    <c:if test="${searching}">
    var select = document.getElementById("filterList");
    if (select) {
        document.getElementById("filterList").value = '${param.filterState}';
    }
    </c:if>
</script>
<%--    an invisible frame to handle form collapse--%>
<c:set var="iFrameSrc" value="/html/blank.html"/>
<iframe name="codeframe" id="codeframe" src="<c:url value="${iFrameSrc}" />"
        style="position: absolute; top: 0px; left: 0px; width: 0; height: 0; display:none"></iframe>
<iframe name="codeframe2" id="codeframe2" src="<c:url value="${iFrameSrc}" />"
        style="position: absolute; top: 0px; left: 0px; width: 0; height: 0; display:none"></iframe>
<jsp:include page="/html/footer.html"/>
