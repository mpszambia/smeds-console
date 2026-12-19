<%@ taglib prefix="util" uri="mps-util" %>
<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.OrganizationResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.Location" %>
<%@ page import="com.ads.agropay.persistence.security.views.Role" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.OrganizationVault" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page import="com.ads.agropay.persistence.views.enums.CashManagementRequestType" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<util:noCache/>

<%
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);

    boolean hasCashBox = false;
    boolean managesVault = false;
    boolean branchIsClosed = false;
    boolean isBranchOnline = false;

    Double availableCash = Double.valueOf("0");
    Double vaultBalance = Double.valueOf("0");
    Double openingBalance = Double.valueOf("0");

    String module = "";
    long locationId = -1;


    OrganizationResource organizationResource = ConsoleApplicationCore.getInstance().getOrganizationResource();
    Role currentRole = currentUser.getRole();
    if (currentRole != null && currentRole.getRoleId() > 0) {
        hasCashBox = currentRole.isCashBoxRequired();
        managesVault = currentRole.isManagesVault();
    }

    module = request.getParameter("module");
    module = (module != null ? module : "");
    locationId = currentUser.getLocationId();
    Location location = currentUser.getLocation();
    pageContext.setAttribute("currentLocation", location);
    Double cashBoxTotal = Double.valueOf("0");
    OrganizationVault vault = null;
    if (managesVault) {
        Long organizationId = currentUser.getOrganizationId();
        RestResponse<OrganizationVault> organizationVaultRestResponse = organizationResource.getOrganizationVault(organizationId.intValue());
        if (organizationVaultRestResponse.isSuccess()) {
            vault = organizationVaultRestResponse.getPayload();
            availableCash = vault.getAccountBalance();

        }
    }
    pageContext.setAttribute("locationId", locationId);
    pageContext.setAttribute("module", module);
    pageContext.setAttribute("currentUser", currentUser);
    pageContext.setAttribute("branchIsClosed", branchIsClosed);
    pageContext.setAttribute("availableCash", availableCash);
    pageContext.setAttribute("vaultBalance", vaultBalance);
    pageContext.setAttribute("openingBalance", openingBalance);
    pageContext.setAttribute("managesVault", managesVault);
    pageContext.setAttribute("hasCashBox", hasCashBox);
    pageContext.setAttribute("TRANSFER_IN", CashManagementRequestType.CLERK_VAULT_TRANSFER_IN.getType());
    pageContext.setAttribute("TRANSFER_OUT", CashManagementRequestType.CLERK_VAULT_TRANSFER_OUT.getType());
    pageContext.setAttribute("MANAGER_VAULT_TRANSFER_IN", CashManagementRequestType.MANAGER_VAULT_TRANSFER_IN.getType());
    pageContext.setAttribute("MANAGER_VAULT_TRANSFER_OUT", CashManagementRequestType.MANAGER_VAULT_TRANSFER_OUT.getType());


%>

<c:set var="decimalNumbers" value="2"/>
<c:set var="currencyFormat" value="###,###.00"/>

<html>
<head><title>Cash Receipt</title>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">

    <script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/scripts.js"/>"></script>
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/submission.js"/>"></script>
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/NumberToWords.js"/>"></script>
    <style type="text/css">
        .findercontexttable {
            border-left: 10px #F7F7FF solid;
            border-top: 5px #F7F7FF solid;
            border-bottom: 5px #F7F7FF solid;
            background-color: #F7F7FF;
        }

        .findercontexttableborder {
            border-left: 1px #9CBEE7 solid;
            border-right: 1px #9CBEE7 solid;
            border-top: 1px #9CBEE7 solid;
            border-bottom: 1px #9CBEE7 solid;
        }

        .specialTD {
            border-left-color: #96c4ec;
            border-left-style: solid;
            border-left-width: 1px;

        }

        .specialBottomLine {
            border-bottom-color: #96c4ec;
            border-bottom-style: solid;
            border-bottom-width: 1px;
        }

        .tableHeading1 {
            font-size: 14px;
            font-weight: bold;
        }

        .tableHeading2 {
            font-weight: bold;
        }

        .contexticon {
            border-right: 1px #9CBEE7 solid;
        }
    </style>
    <script type="text/javascript">


        function contains(parent, child) {
            if (parent.indexOf(child) >= 0) {
                return true;
            }
            else {
                return false;
            }
        }


        function processRequest(btnId) {
            document.getElementById('commands').disabled = true;

            var url = '';

            var requestId = document.getElementById('requestId').value;

            if (btnId == 'btnAccept') {
                url = "<c:url value="actionApproveRequest.jsp"/>?requestId=" + requestId;
                //        processRequest = blockIt();
            }
            else if (btnId == 'btnReject') {
                url = "<c:url value="actionRejectRequest.jsp"/>?requestId=" + requestId;
                //        processRequest = blockIt();
            }

            var ajaxRequest = GetBrowserXMLHttpRequest();
            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function () {

                if (ajaxRequest.readyState == 4) {
                    var response = ajaxRequest.responseText;
                    response = response.trim();

                    document.getElementById('responseMessage').innerHTML = response;
                    document.getElementById('commands').style.display = "none";

                    if (contains(response, 'approved') || contains(response, 'rejected')) {

                        var row = 'tr' + requestId + '';
                        var rw = document.getElementById(row);
                        if (rw != null) {
                            rw.style.display = "none";
                        }

                    }

                }
            };
            ajaxRequest.open("GET", url, true);
            ajaxRequest.send(null);
        }

        function addDecimalZero(fieldValue) {
            var returnValue = fieldValue;

            var tempArray = returnValue.split('.');
            if (tempArray.length > 1) {
                var temp = tempArray[0];

                if (temp > 0)
                    returnValue = temp;
                else
                    returnValue = temp + ".00";
            }
            else {
                if (returnValue == 0)
                    returnValue += ".00";
            }

            return returnValue;
        }

        function removeDecimalZero(fieldValue) {
            var returnValue = unformatCurrency(fieldValue);
            var tempArray = returnValue.split('.');
            if (tempArray.length > 1) {
                var temp = tempArray[1];
                if (isEmpty(temp)) {
                    if (temp == "00" || temp == "00") {
                        returnValue = tempArray[0];
                    }
                }
                else {
                    returnValue = tempArray[0];
                }
            }

            return returnValue;
        }

        function doOnLoad() {
            tempProcessForm = processRequest;

            <c:if test="${hasCashBox && !managesVault}">
            //    current user is a consultant, display their branch cashbox summary
            displayCashBoxSummary('${currentUser.userId}', 'BRANCH');
            </c:if>
        }

        function tempProcessForm() {

        }

        function hideForm() {
            document.getElementById("sep").style.display = "none";
            document.getElementById("cashBoxDrillDown").style.display = "none";
        }


        function formatCurrency(amount) {

            return roundNumber(amount, 2);


        }

        function makeServerCall(url) {
            var ajaxRequest = GetBrowserXMLHttpRequest();
            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function () {

                if (ajaxRequest.readyState == 4) {
                    var response = ajaxRequest.responseText;
                    response = response.trim();

                    var row = response.split("*");
                    if (row.length > 2) {
                        var cashBoxAmt = row[0];
                        var vaultAmt = row[1];
                        var difference = row[2];

                        document.getElementById("cashBoxLimit").innerHTML = "" + ((cashBoxAmt != 0) ? formatCurrency(cashBoxAmt) : "0.00");
                        document.getElementById("vaultAvailableCash").innerHTML = "" + ((difference != 0) ? formatCurrency(difference) : "0.00");
                        document.getElementById("locationCash").value = formatCurrency(difference);
                        document.getElementById("cashBoxAmt").value = formatCurrency(cashBoxAmt);

                    }

                }
            };
            ajaxRequest.open("GET", url, true);
            ajaxRequest.send(null);

        }

        function hideRequestDetails() {
            document.getElementById('requestDetails').style.display = "none";
        }

        function displayRequestDetails(requestId) {
            var commands = document.getElementById('commands');
            commands.style.display = "block";
            commands.disabled = false;

            document.getElementById('requestDetails').style.display = "block";
            var url = "<c:url value="actionRequestDetails.jsp"/>?requestId=" + requestId;
            var ajaxRequest = GetBrowserXMLHttpRequest();
            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function () {

                if (ajaxRequest.readyState == 4) {
                    var response = ajaxRequest.responseText;
                    response = response.trim();

                    var row = response.split("|");
                    if (row.length > 2) {
                        var requester = row[0];
                        var cashBoxOwner = row[1];
                        var amountRequested = row[2];
                        var requestType = row[3];

                        document.getElementById("cashBoxOwner").innerHTML = '<font size="1" face="Tahoma"><b>' + cashBoxOwner + ' </b></font>';
                        document.getElementById("requestedBy").innerHTML = '<font size="1" face="Tahoma"><b>' + requester + ' </b></font>';
                        document.getElementById("requestType").innerHTML = '<font size="1" face="Tahoma"><b>' + requestType + ' </b></font>';
                        document.getElementById("amountRequested").innerHTML = ((amountRequested != 0) ? formatCurrency(amountRequested) : "0.00");
                        document.getElementById("requestId").value = requestId;
                        document.getElementById('responseMessage').innerHTML = "";

                    }
                }
            };
            ajaxRequest.open("GET", url, true);
            ajaxRequest.send(null);
        }

        function hideCashBoxSummary() {
            document.getElementById("sep").style.display = "none";
            document.getElementById("cashBoxSummary").style.display = "none";
        }

        function displayCashBoxSummary(cashBoxId, cashBoxType) {
            document.getElementById("sep").style.display = "block";
            document.getElementById("cashBoxSummary").style.display = "block";

            var url = "<c:url value="actionCashboxDrillDown.jsp"/>?cashBoxType=" + cashBoxType + "&consultantId=" + cashBoxId + "&locationId=${currentUser.locationId}";

            var ajaxRequest = GetBrowserXMLHttpRequest();
            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function () {
                if (ajaxRequest.readyState == 4) {
                    var response = ajaxRequest.responseText;
                    response = response.trim();

                    var items = response.split("*");
                    if (items.length > 7) {
                        var startingBalance = items[0];
                        var cashInjection = items[1];
                        var cashIn = items[2];
                        var cashOut = items[3];
                        var cashReceipt = items[4];
                        var reversals = items[5];
                        var cancellations = items[6];
                        var cashOnHand = items[7];
                        var cashBoxOwner = items[10];

                        document.getElementById("startingBalance").innerHTML = "<font face=\"Tahoma\">" + ((startingBalance != 0) ? formatCurrency(startingBalance) : "0.00") + "</font>";
                        document.getElementById("cashInjection").innerHTML = "<font face=\"Tahoma\">" + ((cashInjection != 0) ? formatCurrency(cashInjection) : "0.00") + "</font>";
                        document.getElementById("cashIn").innerHTML = "<font face=\"Tahoma\">" + ((cashIn != 0) ? formatCurrency(cashIn) : "0.00") + "</font>";
                        document.getElementById("cashOut").innerHTML = "<font face=\"Tahoma\">" + ((cashOut != 0) ? formatCurrency(cashOut) : "0.00") + "</font>";
                        document.getElementById("cashReceipt").innerHTML = "<font face=\"Tahoma\">" + ((cashReceipt != 0) ? formatCurrency(cashReceipt) : "0.00") + "</font>";
                        document.getElementById("reversals").innerHTML = "<font face=\"Tahoma\">" + ((reversals != 0) ? formatCurrency(reversals) : "0.00") + "</font>";
                        document.getElementById("cancellations").innerHTML = "<font face=\"Tahoma\">" + ((cancellations != 0) ? formatCurrency(cancellations) : "0.00") + "</font>";
                        document.getElementById("cashOnHand").innerHTML = "<font face=\"Tahoma\"><b>" + ((cashOnHand != 0) ? formatCurrency(cashOnHand) : "0.00") + "</b></font>";

                        var vaultAmt = items[8];
                        var difference = items[9];

                        if (${managesVault}) {
                            document.getElementById("locationCash").value = formatCurrency(difference);
                            document.getElementById("drillDownTitle").innerHTML = "<b><a onclick=\"hideCashBoxSummary();\" title=\"Click here to close summary\" style=\"cursor: hand;\">" + cashBoxOwner + "</a></b>'s " + cashBoxType + " Transaction Account (ZMW)";
                        } else {
                            document.getElementById("drillDownTitle").innerHTML = "<b>" + cashBoxOwner + "</b>'s " + cashBoxType + " Transaction Account (ZMW)";
                        }
                    }
                }
            };
            ajaxRequest.open("GET", url, true);
            ajaxRequest.send(null);

        }

    </script>
</head>
<c:url var="iconBase" value="/images"/>
<c:set var="dateFormat" value="dd/MM/yyyy, HH:mm"/>
<body leftmargin="8" topmargin="8" marginwidth="0" marginheight="0" onload="doOnLoad();"
      background="${iconBase}/body_white.gif" style="cursor:default;">
<sql:setDataSource dataSource="jdbc/ads"/>
<sql:query var="locationData">
    select * from locations where locationId = ?
    <sql:param value="${locationId}"/>
</sql:query>
<c:choose>
    <c:when test="${locationData.rowCount == 0}">
        <center><img src='<c:url value="/images/icons/alert_big.gif"/>'></center>
        <br>
        <center>The location you have selected no longer exists.</center>
    </c:when>
    <c:otherwise>
        <c:forEach items="${locationData.rows}" var="row">
            <c:set var="locName" value="${row.locationName}"/>
            <table class="tableoff" align="center" width="100%" cellspacing="0" cellpadding="0" border="0">
                <tr>
                    <td>
                        <table width="100%" border="0" cellspacing="0" cellpadding="2">
                            <tr bgcolor="#9CBEE7">
                                <td align="center"><b>${row.locationName} (${row.city})</b></td>
                            </tr>
                        </table>
                    </td>
                </tr>
            </table>
            <br/>
            <table id="LocationsBox0"
                   <c:if test="${cookie.LocationsBox0.value == 1}">style="display:none"</c:if>
                   class="findercontexttableborder" width="100%" border="0" cellspacing="0" cellpadding="0">
                <tr>
                    <td>

                        <table class="findercontexttable">
                            <tr style="height:300px">
                                <td>
                                        <%--Transfer In--%>
                                    <table>

                                        <c:choose>
                                            <c:when test="${branchIsClosed}">
                                                <tr>
                                                    <td>&nbsp;Transaction Account transfer funds in: <i>Location
                                                        is
                                                        closed. No Cash Receipts can take place
                                                        today.</i>
                                                    </td>
                                                </tr>

                                            </c:when>
                                            <c:otherwise>
                                                <c:choose>
                                                    <c:when test="${isBranchOnline && module==offlineModuleName}">
                                                        <tr>
                                                            <td>&nbsp;Transaction Account transfer funds in: <i>Location is
                                                                online. Cash receipts can only be performed by the
                                                                Branch Manager.</i>
                                                            </td>
                                                        </tr>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <c:choose>
                                                            <c:when test="${!isBranchOnline && module!=offlineModuleName}">
                                                                <tr>
                                                                    <td>&nbsp;Transaction Account funds transfer. <i>Location is
                                                                        offline. Transaction account transfers can only be
                                                                        performed by the Hub.</i>
                                                                    </td>
                                                                </tr>
                                                            </c:when>
                                                            <c:otherwise>
                                                                <tr>
                                                                    <td valign="top">
                                                                        <div style="overflow:auto;min-height:200px;height:350px;vertical-align:top;">
                                                                                <%-- Display list of pending requests --%>
                                                                            <table cellpadding="2" cellspacing="5">
                                                                                <tr class="tableHeading1">
                                                                                    <td colspan="3">Transfer-In Pending
                                                                                        Transactions
                                                                                    </td>
                                                                                </tr>
                                                                                <tr class="tableHeading2">
                                                                                    <td>Requester</td>
                                                                                    <td>Amount</td>
                                                                                    <td>Type</td>
                                                                                    <td>Date</td>
                                                                                </tr>
                                                                                <c:choose>
                                                                                    <c:when test="${currentLocation.decentralized}">
                                                                                        <c:choose>
                                                                                            <c:when test="${(managesVault && !hasCashBox) || module==offlineModuleName}">
                                                                                                <%--'Branch Manager'--%>
                                                                                                <sql:query
                                                                                                        var="pendingRequestData">
                                                                                                    SELECT u.firstName,u.lastName,r.requestId,r.vaultId,r.cashBoxId,r.amountRequested,r.requestType,r.dateRequested
                                                                                                    FROM cash_management_requests r
                                                                                                    JOIN users u ON r.cashBoxId = u.userId
                                                                                                    WHERE u.latest = true
                                                                                                    AND u.active = true
                                                                                                    AND decisionTaken = false
                                                                                                    AND vaultId = ?
                                                                                                    AND requestType in ( ?,?)
                                                                                                    ORDER BY r.dateRequested DESC
                                                                                                    <sql:param
                                                                                                            value="${locationId}"/>
                                                                                                    <sql:param
                                                                                                            value="${TRANSFER_IN}"/>
                                                                                                    <sql:param
                                                                                                            value="${MANAGER_VAULT_TRANSFER_IN}"/>
                                                                                                </sql:query>
                                                                                            </c:when>
                                                                                            <c:otherwise>
                                                                                                <c:choose>
                                                                                                    <c:when test="${managesVault && hasCashBox}">
                                                                                                        <%--'Lead consultant'--%>
                                                                                                        <sql:query
                                                                                                                var="pendingRequestData">
                                                                                                            SELECT u.firstName,u.lastName,r.requestId,r.vaultId,r.cashBoxId,r.amountRequested,r.requestType,r.dateRequested
                                                                                                            FROM cash_management_requests r
                                                                                                            JOIN users u ON r.cashBoxId = u.userId
                                                                                                            WHERE u.latest = true
                                                                                                            AND u.active = true
                                                                                                            AND decisionTaken = false
                                                                                                            AND cashBoxId = ?
                                                                                                            AND requestType IN (?,?)
                                                                                                            ORDER BY r.dateRequested DESC
                                                                                                            <sql:param
                                                                                                                    value="${currentUser.userId}"/>
                                                                                                            <sql:param
                                                                                                                    value="${TRANSFER_OUT}"/>
                                                                                                            <sql:param
                                                                                                                    value="${MANAGER_VAULT_TRANSFER_OUT}"/>
                                                                                                        </sql:query>
                                                                                                    </c:when>
                                                                                                    <c:otherwise>
                                                                                                        <c:choose>
                                                                                                            <c:when test="${!managesVault && hasCashBox}">
                                                                                                                <%--'consultant', should only see in-branch figures--%>
                                                                                                                <sql:query
                                                                                                                        var="pendingRequestData">
                                                                                                                    SELECT u.firstName,u.lastName,r.requestId,r.vaultId,r.cashBoxId,r.amountRequested,r.requestType,r.dateRequested
                                                                                                                    FROM cash_management_requests r
                                                                                                                    JOIN users u ON r.requestedBy = u.userId
                                                                                                                    WHERE u.latest = true
                                                                                                                    AND u.active = true
                                                                                                                    AND decisionTaken = false
                                                                                                                    AND cashBoxId = ?
                                                                                                                    AND requestType IN (?)
                                                                                                                    ORDER BY r.dateRequested DESC
                                                                                                                    <sql:param
                                                                                                                            value="${currentUser.userId}"/>
                                                                                                                    <sql:param
                                                                                                                            value="${TRANSFER_OUT}"/>
                                                                                                                </sql:query>
                                                                                                            </c:when>
                                                                                                        </c:choose>
                                                                                                    </c:otherwise>
                                                                                                </c:choose>
                                                                                            </c:otherwise>
                                                                                        </c:choose>

                                                                                        <c:if test="${managesVault || module==offlineModuleName}">
                                                                                            <%--I am a 'manager': display consultant name,amount, date requested--%>
                                                                                            <c:forEach
                                                                                                    items="${pendingRequestData.rows}"
                                                                                                    var="pendingRequest">
                                                                                                <c:set var="requestType"
                                                                                                       value="${pendingRequest.requestType}"
                                                                                                       scope="request"/>
                                                                                                <%
                                                                                                    String requestType = (String) request.getAttribute("requestType");
                                                                                                    CashManagementRequestType type = CashManagementRequestType.fromValue(requestType);
                                                                                                %>
                                                                                                <tr id="tr${pendingRequest.requestId}">
                                                                                                    <td>
                                                                                                        <label>&nbsp;<c:out
                                                                                                                value="${pendingRequest.firstName} ${pendingRequest.lastName}"/></label>
                                                                                                    </td>
                                                                                                    <td><label
                                                                                                            style="position:relative;"
                                                                                                            id="label${pendingRequest.requestId}">
                                                                                                        <a style="cursor: hand;float:none;"
                                                                                                           onclick="displayRequestDetails('${pendingRequest.requestId}')"
                                                                                                           title="Click here to view transfer-in request details">
                                                                                                            <fmt:formatNumber
                                                                                                                    value="${pendingRequest.amountRequested}"
                                                                                                                    type="currency"
                                                                                                                    currencySymbol="K"/></a>
                                                                                                    </label>
                                                                                                    </td>
                                                                                                    <td>
                                                                                                        <label id="label${pendingRequest.requestId}"><%=type%>
                                                                                                        </label>
                                                                                                    </td>
                                                                                                    <td><label
                                                                                                            style="position:relative;"
                                                                                                            id="label${pendingRequest.requestId}"><fmt:formatDate
                                                                                                            value="${pendingRequest.dateRequested}"
                                                                                                            pattern="${dateFormat}"/> </label>
                                                                                                    </td>
                                                                                                </tr>
                                                                                            </c:forEach>
                                                                                        </c:if>
                                                                                        <c:if test="${!managesVault && hasCashBox}">
                                                                                            <%--I am a consultant: display amount,date requested,--%>
                                                                                            <c:forEach
                                                                                                    items="${pendingRequestData.rows}"
                                                                                                    var="pendingRequest">
                                                                                                <c:set var="requestType"
                                                                                                       value="${pendingRequest.requestType}"
                                                                                                       scope="request"/>
                                                                                                <%
                                                                                                    String requestType = (String) request.getAttribute("requestType");
                                                                                                    CashManagementRequestType type = CashManagementRequestType.fromValue(requestType);
                                                                                                %>
                                                                                                <tr id="tr${pendingRequest.requestId}">
                                                                                                    <td>
                                                                                                        &nbsp;${pendingRequest.firstName} ${pendingRequest.lastName}
                                                                                                    </td>
                                                                                                    <td><label
                                                                                                            id="label${pendingRequest.requestId}">
                                                                                                        <a style="cursor: hand;"
                                                                                                           onclick="displayRequestDetails('${pendingRequest.requestId}')"
                                                                                                           title="Click here view transfer-in request details"><fmt:formatNumber
                                                                                                                value="${pendingRequest.amountRequested}"
                                                                                                                type="currency"
                                                                                                                currencySymbol="K"/> </a></label>
                                                                                                    </td>
                                                                                                    <td>
                                                                                                        <label id="label${pendingRequest.requestId}"><%= type %>
                                                                                                        </label>
                                                                                                    </td>
                                                                                                    <td><label
                                                                                                            id="label${pendingRequest.requestId}"><fmt:formatDate
                                                                                                            value="${pendingRequest.dateRequested}"
                                                                                                            pattern="${dateFormat}"/> </label>
                                                                                                    </td>
                                                                                                </tr>
                                                                                            </c:forEach>
                                                                                        </c:if>
                                                                                    </c:when>
                                                                                </c:choose>
                                                                            </table>
                                                                        </div>
                                                                    </td>
                                                                    <td valign="middle">
                                                                            <%--Display request details--%>
                                                                        <fieldset id="requestDetails"
                                                                                  style="vertical-align:top;width:100%;height:auto;margin-left:8pt;display:none">
                                                                            <legend><label><a
                                                                                    onclick="hideRequestDetails();"
                                                                                    title="Click to hide details"
                                                                                    style="cursor: hand;">Request
                                                                                Details</a></label></legend>
                                                                            <table cellspacing="3">
                                                                                <tr>
                                                                                    <td align="right">
                                                                                        <label><font size="1"
                                                                                                     face="Tahoma"><b>Transaction Account:&nbsp;&nbsp;</b></font></label>
                                                                                    </td>
                                                                                    <td style="min-width:100px">
                                                                                        <label style="position:relative;"
                                                                                               id="cashBoxOwner"></label>
                                                                                    </td>
                                                                                </tr>
                                                                                <tr>
                                                                                    <td align="right">
                                                                                        <label><font size="1"
                                                                                                     face="Tahoma"><b>Requested
                                                                                            By:&nbsp;&nbsp;</b></font></label>
                                                                                    </td>
                                                                                    <td>
                                                                                        <label style="position:relative;"
                                                                                               id="requestedBy"></label>
                                                                                    </td>
                                                                                </tr>
                                                                                <tr>
                                                                                    <td align="right">
                                                                                        <label><font size="1"
                                                                                                     face="Tahoma"><b>Request
                                                                                            Type:&nbsp;&nbsp;</b></font></label>
                                                                                    </td>
                                                                                    <td>
                                                                                        <label style="position:relative;"
                                                                                               id="requestType"></label>
                                                                                    </td>
                                                                                </tr>
                                                                                <tr>
                                                                                    <td align="right">
                                                                                        <label><font size="1"
                                                                                                     face="Tahoma"><b>Amount:&nbsp;&nbsp;</b></font></label>
                                                                                    </td>
                                                                                    <td>
                                                                                        <label style="position:relative;"
                                                                                               id="amountRequested"><fmt:formatNumber
                                                                                                type="currency"
                                                                                                currencySymbol="K"
                                                                                                value="0.00"
                                                                                                minFractionDigits="0"/> </label>
                                                                                    </td>
                                                                                </tr>

                                                                                <tr id="commands">
                                                                                    <td><input type="hidden"
                                                                                               id="requestId"
                                                                                               name="requestId"></td>
                                                                                    <td align="center"><input
                                                                                            type="submit" id="btnAccept"
                                                                                            name="btnAccept"
                                                                                            value="Accept"
                                                                                            style="width:75px"
                                                                                            onclick="processRequest(this.id);"/>
                                                                                        <input type="submit"
                                                                                               id="btnReject"
                                                                                               name="btnReject"
                                                                                               value="Reject"
                                                                                               style="width:75px"
                                                                                               onclick="processRequest(this.id);"/>
                                                                                    </td>
                                                                                </tr>

                                                                                <tr>
                                                                                    <td align="center" colspan="2">
                                                                                        <label id="responseMessage"></label>
                                                                                    </td>
                                                                                </tr>

                                                                            </table>
                                                                        </fieldset>
                                                                    </td>
                                                                </tr>
                                                            </c:otherwise>
                                                        </c:choose>
                                                    </c:otherwise>
                                                </c:choose>
                                            </c:otherwise>
                                        </c:choose>

                                    </table>

                                </td>
                                <td valign="top">
                                        <%--Cashbox snapshot--%>
                                    <table class="findercontexttable" width="100%" border="0" cellspacing="0"
                                           cellpadding="2">
                                        <tr>
                                            <td>
                                                <table style="cursor: default;" width="100%" border="0" cellspacing="0"
                                                       cellpadding="0">
                                                    <tr>

                                                        <c:choose>
                                                            <c:when test="${managesVault || module == offlineModuleName}">
                                                                <td align="left">
                                                                    <fieldset id="locationCashBoxes"
                                                                              style="margin-left:8pt;display:block;position:relative;left:auto;top:auto">
                                                                        <legend>&nbsp;Location Float Account (ZMW)</legend>
                                                                        <table width="100%" cellpadding="3">
                                                                            <tr>
                                                                                <td>&nbsp;</td>
                                                                                <td>&nbsp;</td>
                                                                                <td>&nbsp;</td>
                                                                                <td align="right"><label><b>Decentralized: </b></label>
                                                                                </td>
                                                                                <td>
                                                                                    <c:choose>
                                                                                        <c:when test="${currentLocation.decentralized}">
                                                                                            <label id="yes"><b>Yes</b></label>
                                                                                        </c:when>
                                                                                        <c:otherwise>
                                                                                            <label id="no"><b>No</b></label>
                                                                                        </c:otherwise>
                                                                                    </c:choose>
                                                                                </td>
                                                                            </tr>
                                                                            <tr>
                                                                                <td>&nbsp;</td>
                                                                                <td>&nbsp;</td>
                                                                                <td>&nbsp;</td>
                                                                                <td width="150px" align="right">
                                                                                    <label><b>Branch Opening
                                                                                        Balance:</b></label>
                                                                                </td>
                                                                                <td width="100px"><label
                                                                                ><fmt:formatNumber
                                                                                        type="currency"
                                                                                        currencySymbol="K"
                                                                                        value="${openingBalance}"/></label>
                                                                                </td>
                                                                            </tr>
                                                                            <tr>
                                                                                <td>&nbsp;</td>
                                                                                <td>&nbsp;</td>
                                                                                <td>&nbsp;</td>
                                                                                <td width="150px" align="right">
                                                                                    <label><b>Float Account available balance:</b>
                                                                                    </label>
                                                                                    <input type="hidden"
                                                                                           id="locationCash" value="<fmt:formatNumber
                                                    value="${availableCash}"/>"/>
                                                                                </td>
                                                                                <td width="100px"><label
                                                                                        id="availableCash"><fmt:formatNumber
                                                                                        type="currency"
                                                                                        currencySymbol="K"
                                                                                        value="${availableCash}"/></label>
                                                                                </td>

                                                                            </tr>
                                                                            <c:choose>
                                                                                <c:when test="${branchIsClosed}">
                                                                                    <tr>
                                                                                        <td>&nbsp;Transaction Account transfer
                                                                                            funds out: <i>Location
                                                                                                is
                                                                                                closed. No Cash Receipts
                                                                                                can take place
                                                                                                today.</i>
                                                                                        </td>
                                                                                    </tr>
                                                                                </c:when>
                                                                                <c:otherwise>
                                                                                    <c:if test="${hasCashBox || managesVault||module==offlineModuleName}">
                                                                                        <tr>
                                                                                            <td colspan="5">
                                                                                                <div style="overflow:auto; height:200px;min-width:300px;width:100%;">
                                                                                                    <table cellpadding="2"
                                                                                                           cellspacing="5">
                                                                                                        <c:choose>
                                                                                                            <c:when test="${currentLocation.decentralized}">
                                                                                                                <c:choose>
                                                                                                                    <c:when test="${(managesVault && !hasCashBox) || module==offlineModuleName}">
                                                                                                                        <sql:query
                                                                                                                                var="cashBoxData">
                                                                                                                            SELECT u.firstName,u.lastName,u.username,tcbx.* FROM transfers_cash_box tcbx,users u
                                                                                                                            WHERE u.userId = tcbx.consultantId AND u.locationId = tcbx.locationId
                                                                                                                            AND u.locationId = ?
                                                                                                                            AND u.latest = true AND u.active = true AND tcbx.latest = true AND tcbx.active = true ORDER BY u.firstName,u.lastName,u.userName;
                                                                                                                            <sql:param
                                                                                                                                    value="${locationId}"/>
                                                                                                                        </sql:query>
                                                                                                                    </c:when>
                                                                                                                    <c:otherwise>
                                                                                                                        <c:choose>
                                                                                                                            <c:when test="${hasCashBox}">
                                                                                                                                <sql:query
                                                                                                                                        var="cashBoxData">
                                                                                                                                    SELECT u.firstName,u.lastName,u.username,tcbx.* FROM transfers_cash_box tcbx,users u
                                                                                                                                    WHERE u.userId = tcbx.consultantId AND u.locationId = tcbx.locationId
                                                                                                                                    AND u.locationId = ?
                                                                                                                                    AND tcbx.consultantId <> ?
                                                                                                                                    AND u.latest = true AND u.active = true AND tcbx.latest = true AND tcbx.active = true ORDER BY u.firstName,u.lastName,u.userName;
                                                                                                                                    <sql:param
                                                                                                                                            value="${currentUser.locationId}"/>
                                                                                                                                    <sql:param
                                                                                                                                            value="${currentUser.userId}"/>
                                                                                                                                </sql:query>
                                                                                                                            </c:when>
                                                                                                                        </c:choose>
                                                                                                                    </c:otherwise>
                                                                                                                </c:choose>


                                                                                                                <c:forEach
                                                                                                                        items="${cashBoxData.rows}"
                                                                                                                        var="cashBox">
                                                                                                                    <tr>
                                                                                                                        <td>
                                                                                                                            &nbsp;${cashBox.firstName} ${cashBox.lastName}</td>
                                                                                                                        <td>
                                                                                                                            <a
                                                                                                                                    style="cursor: hand;"
                                                                                                                                    onclick="displayCashBoxSummary('${cashBox.consultantId}','${cashBox.cashBoxType}');"
                                                                                                                                    title="Click here to display ${cashBox.firstName} ${cashBox.lastName}'s  ${cashBox.cashBoxType} cash box summary.">${cashBox.cashBoxType}</a>
                                                                                                                        </td>
                                                                                                                        <td>
                                                                                                                            <label style="position:relative;"
                                                                                                                                   id="label${cashBox.consultantId}"><fmt:formatNumber
                                                                                                                                    value="${cashBox.availableCash}"
                                                                                                                                    type="currency"
                                                                                                                                    currencySymbol="K"/> </label>
                                                                                                                        </td>
                                                                                                                    </tr>


                                                                                                                </c:forEach>
                                                                                                            </c:when>
                                                                                                            <c:otherwise>
                                                                                                                <sql:query
                                                                                                                        var="cashBoxData">
                                                                                                                    SELECT u.firstName,u.lastName,u.username,tcbx.* FROM transfers_cash_box tcbx,users u
                                                                                                                    WHERE u.userId = tcbx.consultantId AND u.locationId = tcbx.locationId
                                                                                                                    AND u.locationId = ?
                                                                                                                    AND u.latest = true AND u.active = true AND tcbx.latest = true AND tcbx.active = true ORDER BY u.firstName,u.lastName,u.userName;
                                                                                                                    <sql:param
                                                                                                                            value="${currentUser.locationId}"/>
                                                                                                                </sql:query>
                                                                                                                <c:forEach
                                                                                                                        items="${cashBoxData.rows}"
                                                                                                                        var="cashBox">
                                                                                                                    <tr>
                                                                                                                        <td>
                                                                                                                            &nbsp;<label
                                                                                                                                title="Location not under decentralized cash management">${cashBox.firstName} ${cashBox.lastName}</label>

                                                                                                                        </td>
                                                                                                                        <td>
                                                                                                                            <label style="position:relative;"
                                                                                                                                   id="label${cashBox.consultantId}"><fmt:formatNumber
                                                                                                                                    value="${cashBox.availableCash}"
                                                                                                                                    type="currency"
                                                                                                                                    currencySymbol="K"/> </label>
                                                                                                                        </td>
                                                                                                                    </tr>
                                                                                                                </c:forEach>
                                                                                                            </c:otherwise>
                                                                                                        </c:choose>
                                                                                                    </table>
                                                                                                </div>
                                                                                            </td>
                                                                                        </tr>

                                                                                    </c:if>
                                                                                    <c:if test="${!hasCashBox && !managesVault && module != offlineModuleName}">
                                                                                        <tr>
                                                                                            <td>&nbsp;Transaction Account transfer
                                                                                                funds out:
                                                                                                <i>${currentUser.firstName } ${currentUser.lastName}
                                                                                                    is not allowed to
                                                                                                    perform this
                                                                                                    task</i>
                                                                                            </td>

                                                                                        </tr>
                                                                                    </c:if>
                                                                                </c:otherwise>
                                                                            </c:choose>
                                                                            <tr>
                                                                                <td>&nbsp;</td>
                                                                                <td>&nbsp;</td>
                                                                                <td>&nbsp;</td>
                                                                                <td width="150px" align="right">
                                                                                    <label><b>Branch Total
                                                                                        cash:</b></label>
                                                                                    <input type="hidden"
                                                                                           id="locationTotalCash"
                                                                                           value="<fmt:formatNumber
                                                    value="${vaultBalance}"/>"/>
                                                                                </td>
                                                                                <td width="100px"><label
                                                                                        id="totalCash"><fmt:formatNumber
                                                                                        type="currency"
                                                                                        currencySymbol="K"
                                                                                        value="${vaultBalance}"/></label>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </fieldset>
                                                                </td>
                                                                <td>&nbsp;</td>
                                                                <td class="specialTD" id="sep" style="display:none"
                                                                    align="right">
                                                                    &nbsp;
                                                                </td>
                                                            </c:when>
                                                            <c:otherwise>
                                                                <td>&nbsp;</td>
                                                                <td>&nbsp;</td>
                                                                <td id="sep">&nbsp;</td>
                                                            </c:otherwise>
                                                        </c:choose>

                                                        <td align="right" valign="top">
                                                            <table style="width:100%;height:100%" border="0"
                                                                   cellspacing="10" cellpadding="0">
                                                                <tr>
                                                                    <c:choose>
                                                                        <c:when test="${managesVault || module == offlineModuleName}">
                                                                            <td colspan="2">
                                                                                <div id="cashBoxSummary"
                                                                                     style="display:none">
                                                                                    <table>
                                                                                        <tr>
                                                                                            <td align="center"
                                                                                                valign="middle"
                                                                                                id="cashBoxDrillDown">
                                                                                                <fieldset
                                                                                                        style="width:auto;margin-left:8pt;">
                                                                                                    <legend><label
                                                                                                            id="drillDownTitle"></label>
                                                                                                    </legend>
                                                                                                    <table cellspacing="5">
                                                                                                        <tr>
                                                                                                            <td width="150px">
                                                                                                                <label>Starting
                                                                                                                    Balance:</label>
                                                                                                            </td>
                                                                                                            <td><label
                                                                                                                    id="startingBalance"></label>
                                                                                                            </td>
                                                                                                        </tr>
                                                                                                        <tr>
                                                                                                            <td width="150px">
                                                                                                                <label>Transfer-In:</label>
                                                                                                            </td>
                                                                                                            <td><label
                                                                                                                    id="cashInjection"></label>
                                                                                                            </td>
                                                                                                        </tr>
                                                                                                        <tr>
                                                                                                            <td width="150px">
                                                                                                                <label>Cash-In:</label>
                                                                                                            </td>
                                                                                                            <td><label
                                                                                                                    id="cashIn"></label>
                                                                                                            </td>
                                                                                                        </tr>
                                                                                                        <tr>
                                                                                                            <td width="150px">
                                                                                                                <label>Cash-Out:</label>
                                                                                                            </td>
                                                                                                            <td><label
                                                                                                                    id="cashOut"></label>
                                                                                                            </td>
                                                                                                        </tr>
                                                                                                        <tr>
                                                                                                            <td width="150px">
                                                                                                                <label>Transfer-Out:</label>
                                                                                                            </td>
                                                                                                            <td><label
                                                                                                                    id="cashReceipt"></label>
                                                                                                            </td>
                                                                                                        </tr>
                                                                                                        <tr>
                                                                                                            <td width="150px">
                                                                                                                <label>Reversals:</label>
                                                                                                            </td>
                                                                                                            <td><label
                                                                                                                    id="reversals"></label>
                                                                                                            </td>
                                                                                                        </tr>
                                                                                                        <tr>
                                                                                                            <td width="150px">
                                                                                                                <label>Cancellations:</label>
                                                                                                            </td>
                                                                                                            <td><label
                                                                                                                    id="cancellations"></label>
                                                                                                            </td>
                                                                                                        </tr>
                                                                                                        <tr>
                                                                                                            <td colspan="2"
                                                                                                                class="specialBottomLine">
                                                                                                                &nbsp;
                                                                                                            </td>
                                                                                                        </tr>
                                                                                                        <tr>
                                                                                                            <td width="150px">
                                                                                                                <label class="cashClassification">Cash
                                                                                                                    On-Hand:</label>
                                                                                                            </td>
                                                                                                            <td><label
                                                                                                                    id="cashOnHand"
                                                                                                                    class="cashClassification"></label>
                                                                                                            </td>
                                                                                                        </tr>
                                                                                                    </table>
                                                                                                </fieldset>
                                                                                            </td>
                                                                                        </tr>

                                                                                    </table>
                                                                                </div>
                                                                            </td>
                                                                        </c:when>
                                                                        <c:otherwise>
                                                                            <c:choose>
                                                                                <c:when test="${hasCashBox && !managesVault}">
                                                                                    <td colspan="2">
                                                                                        <div id="cashBoxSummary"
                                                                                             style="display:block">
                                                                                            <table>
                                                                                                <tr>
                                                                                                    <td align="center"
                                                                                                        valign="middle"
                                                                                                        id="cashBoxDrillDown">
                                                                                                        <fieldset
                                                                                                                style="width:auto;margin-left:8pt;">
                                                                                                            <legend>
                                                                                                                <label id="drillDownTitle"></label>
                                                                                                            </legend>
                                                                                                            <table cellspacing="5">
                                                                                                                <tr>
                                                                                                                    <td width="150px">
                                                                                                                        <label>Starting
                                                                                                                            Balance:</label>
                                                                                                                    </td>
                                                                                                                    <td>
                                                                                                                        <label id="startingBalance"></label>
                                                                                                                    </td>
                                                                                                                </tr>
                                                                                                                <tr>
                                                                                                                    <td width="150px">
                                                                                                                        <label>Transfer-In:</label>
                                                                                                                    </td>
                                                                                                                    <td>
                                                                                                                        <label id="cashInjection"></label>
                                                                                                                    </td>
                                                                                                                </tr>
                                                                                                                <tr>
                                                                                                                    <td width="150px">
                                                                                                                        <label>Cash-In:</label>
                                                                                                                    </td>
                                                                                                                    <td>
                                                                                                                        <label id="cashIn"></label>
                                                                                                                    </td>
                                                                                                                </tr>
                                                                                                                <tr>
                                                                                                                    <td width="150px">
                                                                                                                        <label>Cash-Out:</label>
                                                                                                                    </td>
                                                                                                                    <td>
                                                                                                                        <label id="cashOut"></label>
                                                                                                                    </td>
                                                                                                                </tr>
                                                                                                                <tr>
                                                                                                                    <td width="150px">
                                                                                                                        <label>Transfer-Out:</label>
                                                                                                                    </td>
                                                                                                                    <td>
                                                                                                                        <label id="cashReceipt"></label>
                                                                                                                    </td>
                                                                                                                </tr>
                                                                                                                <tr>
                                                                                                                    <td width="150px">
                                                                                                                        <label>Reversals:</label>
                                                                                                                    </td>
                                                                                                                    <td>
                                                                                                                        <label id="reversals"></label>
                                                                                                                    </td>
                                                                                                                </tr>
                                                                                                                <tr>
                                                                                                                    <td width="150px">
                                                                                                                        <label>Cancellations:</label>
                                                                                                                    </td>
                                                                                                                    <td>
                                                                                                                        <label id="cancellations"></label>
                                                                                                                    </td>
                                                                                                                </tr>
                                                                                                                <tr>
                                                                                                                    <td colspan="2"
                                                                                                                        class="specialBottomLine">
                                                                                                                        &nbsp;
                                                                                                                    </td>
                                                                                                                </tr>
                                                                                                                <tr>
                                                                                                                    <td width="150px">
                                                                                                                        <label class="cashClassification">Cash
                                                                                                                            On-Hand:</label>
                                                                                                                    </td>
                                                                                                                    <td>
                                                                                                                        <label id="cashOnHand"
                                                                                                                               class="cashClassification"></label>
                                                                                                                    </td>
                                                                                                                </tr>
                                                                                                            </table>
                                                                                                        </fieldset>
                                                                                                    </td>
                                                                                                </tr>

                                                                                            </table>
                                                                                        </div>
                                                                                    </td>
                                                                                </c:when>
                                                                            </c:choose>
                                                                        </c:otherwise>
                                                                    </c:choose>
                                                                </tr>
                                                            </table>

                                                        </td>

                                                    </tr>
                                                </table>
                                            </td>
                                        </tr>
                                    </table>

                                </td>
                            </tr>
                        </table>


                    </td>
                </tr>
            </table>
        </c:forEach>
    </c:otherwise>
</c:choose>

</body>
</html>
