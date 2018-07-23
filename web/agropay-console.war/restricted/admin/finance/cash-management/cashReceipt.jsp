<%@ page import="com.mps.transfers.Constants" %>
<%@ page import="com.mps.transfers.domain.business.interfaces.AddressControllerInterface" %>
<%@ page import="com.mps.transfers.domain.business.interfaces.FundsControllerInterface" %>
<%@ page import="com.mps.transfers.domain.business.interfaces.SecurityControllerInterface" %>
<%@ page import="com.mps.transfers.domain.model.enums.CashBoxType" %>
<%@ page import="com.mps.transfers.domain.model.enums.VaultTransactionType" %>
<%@ page import="com.mps.transfers.domain.model.persistence.DatabaseConnector" %>
<%@ page import="com.mps.transfers.security.web.views.Location" %>
<%@ page import="com.mps.transfers.security.web.views.Role" %>
<%@ page import="com.mps.transfers.security.web.views.User" %>
<%@ page import="com.mps.transfers.spring.SpringApplicationContext" %>
<%@ page import="org.hibernate.Session" %>
<%@ page import="java.sql.*" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="util" uri="mps-util" %>
<%--
  Created by IntelliJ IDEA.
  User: david.mulenga
  Date: Feb 27, 2012
  Time: 9:55:48 AM
  To change this template use File | Settings | File Templates.
--%>


<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<util:noCache/>

<%
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    Location currentLocation = null;

    boolean hasCashBox = false;
    boolean managesVault = false;

//    Boolean isCentralUser = false;
    Boolean currentUserCanInject = false;
    boolean branchIsClosed = false;
    boolean isBranchOnline = false;
    boolean isBranchManager = false;
    boolean isBackOfficeUser = false;

    Session hbmSession = null;
    Connection connection = null;
    Statement statement = null;
    ResultSet resultSet = null;

    Double maxAdjustmentAmt = Double.valueOf("0");
    Double vaultBalance = Double.valueOf("0");
    Double cashBoxBalance = Double.valueOf("0");
    Double openingBalance = Double.valueOf("0");
    Double cashBoxOpeningBalance = Double.valueOf("0");
    String module = "";
    long locationId = -1;
    String offlineModuleName = Constants.MODULE_OFFLINE;

    try {

        connection = DatabaseConnector.getConnection();

        Role currentRole = currentUser.getRole();
        if (currentRole != null && currentRole.getRoleId() > 0) {
            hasCashBox = currentRole.isCashBoxRequired();
            managesVault = currentRole.isManagesVault();
        }
        FundsControllerInterface fundsController = (FundsControllerInterface) SpringApplicationContext.getApplicationContext().getBean("fundsController");

        AddressControllerInterface addressController = (AddressControllerInterface) SpringApplicationContext.getApplicationContext().getBean("addressController");
        SecurityControllerInterface securityController = (SecurityControllerInterface) SpringApplicationContext.getApplicationContext().getBean("securityController");


        module = request.getParameter("module");
        if (module != null && module.equalsIgnoreCase(offlineModuleName)) {
            /**
             * This is an offline operation, get location id as a parameter
             */
            String locationIdStr = request.getParameter("locationId");
            locationId = Long.parseLong(locationIdStr);
        } else {
            locationId = currentUser.getLocationId();
        }


        currentLocation = addressController.getLocationById(locationId);

        boolean currentRoleManagesVault = currentUser.currentRoleManagesVault();
        boolean branchHead = currentUser.isManager();

        if (currentUser.isCentralUser()) {
            isBackOfficeUser = true;
        } else {
            if (currentRoleManagesVault || branchHead) {
                isBranchManager = true;
            }
        }

        isBranchOnline = securityController.isBranchOnline(locationId);

        branchIsClosed = fundsController.isBranchClosed(locationId);


        //Calculate the available cash. This is the branch total less the sum of the consultants cashBoxes.
        //if the current user is a lead consultant, the available cash is their cash box available cash

        vaultBalance = fundsController.getFundsAtLocation(locationId);

        if (hasCashBox) {

            cashBoxOpeningBalance = fundsController.getCashBoxOpeningBalance(currentUser.getUserId(), new Date(System.currentTimeMillis()), CashBoxType.BRANCH);
            cashBoxBalance = fundsController.getFundsAtCashBox(currentUser.getUserId(), CashBoxType.BRANCH);
        }

        if (managesVault || module.equalsIgnoreCase(offlineModuleName)) {

            String sqlCashBoxAmt = "SELECT SUM(availableCash) AS cashBoxTotal FROM transfers_cash_box " +
                    "WHERE locationId = " + locationId + " AND latest = true AND active = true;";
            Double cashBoxTotal = Double.valueOf("0");

            statement = connection.createStatement();
            resultSet = statement.executeQuery(sqlCashBoxAmt);

            while (resultSet.next()) {
                cashBoxTotal = resultSet.getDouble("cashBoxTotal");
            }

            maxAdjustmentAmt = vaultBalance - cashBoxTotal;

        } else if (hasCashBox) {

            maxAdjustmentAmt = cashBoxBalance;
        }

        String openingBalanceQuery = "SELECT availableCash FROM transfers_vault " +
                "WHERE locationId = " + locationId + " AND DATE(transactionTime) = DATE(NOW()) AND transactionReference = '" + VaultTransactionType.OPENING_BALANCE.toString() + "';";

        statement = connection.createStatement();
        resultSet = statement.executeQuery(openingBalanceQuery);

        while (resultSet.next()) {
            openingBalance = resultSet.getDouble("availableCash");
        }


        pageContext.setAttribute("availableCashFormatted", maxAdjustmentAmt);
        pageContext.setAttribute("cashBoxBalanceFormatted", cashBoxBalance);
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

    pageContext.setAttribute("isBranchManager", isBranchManager);
    pageContext.setAttribute("isBackOfficeUser", isBackOfficeUser);
    pageContext.setAttribute("isBranchOnline", isBranchOnline);
    pageContext.setAttribute("locationId", locationId);
    pageContext.setAttribute("module", module);
    pageContext.setAttribute("offlineModuleName", offlineModuleName);
    pageContext.setAttribute("currentLocation", currentLocation);
    pageContext.setAttribute("hasCashBox", hasCashBox);
    pageContext.setAttribute("managesVault", managesVault);
    pageContext.setAttribute("currentUser", currentUser);
//    pageContext.setAttribute("isCentralUser", isCentralUser);
    pageContext.setAttribute("branchIsClosed", branchIsClosed);
    pageContext.setAttribute("availableCash", maxAdjustmentAmt);
    pageContext.setAttribute("vaultBalance", vaultBalance);
    pageContext.setAttribute("cashBoxBalance", cashBoxBalance);
    pageContext.setAttribute("openingBalance", openingBalance);
    pageContext.setAttribute("cashBoxOpeningBalance", cashBoxOpeningBalance);
%>

<c:set var="numberFormat" value="###,###"/>
<c:set var="decimalPlaces" value="2"/>

<html>
<head><title>Cash Receipt</title></head>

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
        border-right-color: #96c4ec;
        border-right-style: solid;
        border-right-width: 1px;

    }

    .specialBottomLine {
        border-bottom-color: #96c4ec;
        border-bottom-style: solid;
        border-bottom-width: 1px;
    }

    .contexticon {
        border-right: 1px #9CBEE7 solid;
    }

    .firstindent:first-line {
        margin-left: 1.5em;
    }

</style>

<script type="text/javascript">

    function formatCurrency(amount) {

        return roundNumber(amount, 2);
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
        tempProcessForm = processCashReceipt;
    }

    function tempProcessForm() {

    }

    function processCashReceipt() {
        var module = '${module}';
        var offlineModuleName = '${offlineModuleName}';
        if (module == offlineModuleName) {

            document.getElementById('commands').disabled = true;

            var cashBoxAmt = document.getElementById("cashBoxAmt").value;
            var amountRequested;
            var objAmountRequested;
            var targetLogTable;
            var consultantId;
            var cashBoxType;

            objAmountRequested = document.getElementById("receiptAmount");
            amountRequested = objAmountRequested.value;
            targetLogTable = 'proposedInjections';
            consultantId = document.getElementById("consultantId").value;
            cashBoxType = document.getElementById("cashBoxType").value;

//        cashBoxAmt = removeDecimalZero(cashBoxAmt);
//        amountRequested = removeDecimalZero(amountRequested);

            if (amountRequested <= 0) {
                alert('Please enter transfer amount.');
                objAmountRequested.focus();
                return false;
            }

            var dif = parseFloat(cashBoxAmt) - parseFloat(amountRequested);

            if (dif < 0) {
                alert('Please enter an amount not greater than ' + formatCurrency(cashBoxAmt));
                return false;
            }

            var url = "<c:url value="actionReceiveCash.jsp"/>?cashBoxType=" + cashBoxType + "&consultantId=" + consultantId + "&receiptAmount=" + amountRequested;

            makeServerCall2(url, consultantId, targetLogTable);

            processCashReceipt = blockIt();
        }
    }

    function hideForm(formId) {
        document.getElementById("sep").style.display = "none";
        document.getElementById(formId).style.display = "none";
    }

    function ensurePositiveBalance(injectionAmt) {

        var locationCash = document.getElementById("locationCash").value;

        locationCash = removeDecimalZero(locationCash);
        var newLocationCash = locationCash - unformatCurrency(injectionAmt.value);

    }

    function hideCashBoxSummary() {
        document.getElementById("sep").style.display = "none";
        document.getElementById("cashBoxSummary").style.display = "none";
    }

    function showFundReceiptForm(cashBoxOwner, cashBoxType, consultantId) {

        var commands = document.getElementById('commands');
        document.getElementById('input').style.display = 'block';
        commands.style.display = "block";
        commands.disabled = false;

        document.getElementById('responseMessage').innerHTML = '';
        document.getElementById("sep").style.display = "block";
        document.getElementById("fundAllocationForm").style.display = "block";
        document.getElementById("consultantName").innerHTML = "<a onclick='hideForm(\"fundAllocationForm\");' title='Click to hide form' style='cursor:hand'>Receive from <b>" + cashBoxOwner + "</b>'s " + cashBoxType + " Cashbox </a>";
        document.getElementById("consultantId").value = consultantId;
        document.getElementById("receiptAmount").value = "0.00";
        document.getElementById("cashBoxType").value = cashBoxType;

        deleteRequestRows('proposedInjections');

        var url = "<c:url value="actionAvailableAmts.jsp"/>?cashBoxType=" + cashBoxType + "&consultantId=" + consultantId + "&locationId=${locationId}&module=${param.module}";
        makeServerCall(url, consultantId);

        displayCashBoxSummary(consultantId, cashBoxType);
    }

    function deleteRequestRows(target) {
        try {
            var table = document.getElementById(target);
            var rowCount = table.rows.length;
            for (var i = 0; i < rowCount; i++) {
                table.deleteRow(i);
                table.refresh();
            }
        } catch (e) {
            //alert(e);
        }
    }

    function onRecall(e, obj) {
        var btnId;
        if (obj != null) {
            btnId = obj.id;
        }
        else {
            btnId = this.id;
        }

        var url = "<c:url value="actionRejectRequest.jsp"/>?requestId=" + btnId;

        var ajaxRequest = GetBrowserXMLHttpRequest();
        // Create a function that will receive data sent from the server
        ajaxRequest.onreadystatechange = function () {

            if (ajaxRequest.readyState == 4) {
                var response = ajaxRequest.responseText;
                response = response.trimAll();

                document.getElementById('responseMessage').innerHTML = response;

                var cashBoxId;
                var targetLogTable;
                if (${managesVault || module == offlineModuleName}) {
                    cashBoxId = document.getElementById("consultantId").value;
                    targetLogTable = 'proposedInjections';
                }
                else if (${hasCashBox && !managesVault}) {
                    cashBoxId = ${currentUser.userId};
                    targetLogTable = 'proposedTransferIn';
                }

                loadPendingRequests(cashBoxId, targetLogTable);
            }
        };
        ajaxRequest.open("GET", url, true);
        ajaxRequest.send(null);
    }


    function displayCashBoxSummary(consultantId, cashBoxType) {
        document.getElementById("sep1").style.display = "block";
        document.getElementById("cashBoxSummary").style.display = "block";

        var url = "<c:url value="actionCashboxDrillDown.jsp"/>?cashBoxType=" + cashBoxType + "&consultantId=" + consultantId + "&locationId=${locationId}";

        var ajaxRequest = GetBrowserXMLHttpRequest();
        // Create a function that will receive data sent from the server
        ajaxRequest.onreadystatechange = function () {
            if (ajaxRequest.readyState == 4) {
                var response = ajaxRequest.responseText;
                response = response.trimAll();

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

                    document.getElementById("startingBalance").innerHTML = "<font face=\"Tahoma\">K" + ((startingBalance != 0) ? formatCurrency(startingBalance) : "0.00") + "</font>";
                    document.getElementById("cashInjection").innerHTML = "<font face=\"Tahoma\">K" + ((cashInjection != 0) ? formatCurrency(cashInjection) : "0.00") + "</font>";
                    document.getElementById("cashIn").innerHTML = "<font face=\"Tahoma\">K" + ((cashIn != 0) ? formatCurrency(cashIn) : "0.00") + "</font>";
                    document.getElementById("cashOut").innerHTML = "<font face=\"Tahoma\">K" + ((cashOut != 0) ? formatCurrency(cashOut) : "0.00") + "</font>";
                    document.getElementById("cashReceipt").innerHTML = "<font face=\"Tahoma\">K" + ((cashReceipt != 0) ? formatCurrency(cashReceipt) : "0.00") + "</font>";
                    document.getElementById("reversals").innerHTML = "<font face=\"Tahoma\">K" + ((reversals != 0) ? formatCurrency(reversals) : "0.00") + "</font>";
                    document.getElementById("cancellations").innerHTML = "<font face=\"Tahoma\">K" + ((cancellations != 0) ? formatCurrency(cancellations) : "0.00") + "</font>";
                    document.getElementById("cashOnHand").innerHTML = "<font face=\"Tahoma\"><b>K" + ((cashOnHand != 0) ? formatCurrency(cashOnHand) : "0.00") + "</b></font>";

                    var vaultAmt = items[8];
                    var difference = items[9];

                    document.getElementById("locationCash").value = formatCurrency(difference);
                    document.getElementById("drillDownTitle").innerHTML = "<b><a onclick=\"hideCashBoxSummary();\" title=\"Click here to close summary\" style=\"cursor: hand;\">" + cashBoxOwner + "</a></b>'s Cashbox";

                }
            }
        };
        ajaxRequest.open("GET", url, true);
        ajaxRequest.send(null);

    }


    function makeServerCall(url, cashBoxId) {

        var ajaxRequest = GetBrowserXMLHttpRequest();
        // Create a function that will receive data sent from the server
        ajaxRequest.onreadystatechange = function () {

            if (ajaxRequest.readyState == 4) {
                var response = ajaxRequest.responseText;
                response = response.trimAll();

                var row = response.split("*");

                if (row.length > 2) {

                    var cashBoxAmt = row[0];
                    var vaultAmt = row[1];
                    var difference = row[2];

                    document.getElementById("cashboxBalance").innerHTML = "K" + ((cashBoxAmt != 0) ? formatCurrency(cashBoxAmt) : "0.00");
                    document.getElementById("locationCash").value = formatCurrency(difference);
                    document.getElementById("cashBoxAmt").value = formatCurrency(cashBoxAmt);
                    document.getElementById("availableBalance").innerHTML = formatCurrency(cashBoxAmt);
                }


                loadPendingRequests(cashBoxId, 'proposedInjections');
            }
        };
        ajaxRequest.open("GET", url, true);
        ajaxRequest.send(null);

    }

    function makeServerCall2(url, cashBox, targetLogTable) {
        var ajaxRequest = GetBrowserXMLHttpRequest();
        // Create a function that will receive data sent from the server
        ajaxRequest.onreadystatechange = function () {

            if (ajaxRequest.readyState == 4) {
                var response = ajaxRequest.responseText;
                response = response.trimAll();

                document.getElementById('responseMessage').innerHTML = response;

                document.getElementById('commands').style.display = "none";
                document.getElementById('input').style.display = "none";

                <%--if(${module != offlineModuleName}){--%>

                loadPendingRequests(cashBox, targetLogTable);
                //            }

            }
        };
        ajaxRequest.open("GET", url, true);
        ajaxRequest.send(null);

    }

    function loadPendingRequests(cashBoxId, target) {
        var url = "<c:url value="../../../ajax/actionLoadPendingRequest.jsp"/>?cashBoxId=" + cashBoxId + "&module=${module}";
        var ajaxRequest = GetBrowserXMLHttpRequest();

        deleteRequestRows(target);
        // Create a function that will receive data sent from the server
        ajaxRequest.onreadystatechange = function () {
            if (ajaxRequest.readyState == 4) {
                var response = ajaxRequest.responseText;
                response = response.trimAll();

                var table = document.getElementById(target);

                var rows = response.split('#');
                if (rows != null && rows.length > 0) {
                    for (var i = 0; i < rows.length; i++) {
                        var dataRow = rows[i];

                        var columns = dataRow.split('|');
                        if (columns != null && columns.length > 1) {
                            var requestId = columns[0];
                            var amountRequested = columns[1];
                            var dateRequested = columns[2];

                            //Add row to the table
                            var rowCount = table.rows.length;
                            var row = table.insertRow(rowCount);

                            var cell1 = row.insertCell(0);
                            cell1.innerHTML = 'Proposed Injection: ';
                            var cell2 = row.insertCell(1);
                            cell2.width = 100;
                            cell2.innerHTML = amountRequested;

                            var cell3 = row.insertCell(2);
                            cell3.width = 100;
                            cell3.innerHTML = dateRequested;

                            var cell4 = row.insertCell(3);
                            var element1 = document.createElement("input");
                            element1.type = "submit";
                            element1.value = "Recall";
                            element1.id = requestId;
                            element1.name = requestId;
                            element1.width = 100;
                            element1.onclick = onRecall;

                            cell4.appendChild(element1);
                        }
                    }
                }
            }
        };
        ajaxRequest.open("GET", url, true);
        ajaxRequest.send(null);
    }

</script>

<c:url var="iconBase" value="/images"/>
<body leftmargin="8" topmargin="8" marginwidth="0" marginheight="0" onload="doOnLoad();"
      background="<c:out value="${iconBase}"/>/body_white.gif" style="cursor:default;">
<input type="hidden" name="cashBoxType" id="cashBoxType"/>
<sql:setDataSource dataSource="jdbc/ads"/>
<sql:query var="locationData">
    SELECT * FROM locations WHERE locationId = ?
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
                                <td align="center"><b><c:out value="${row.locationName} (${row.city})"/></b></td>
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
                        <table class="findercontexttable" width="100%" border="0" cellspacing="0"
                               cellpadding="2">
                            <tr>
                                <td>
                                    <table style="cursor: default;" width="100%" border="0" cellspacing="3"
                                           cellpadding="0">
                                        <tr>
                                            <td width="40%">
                                                <fieldset id="locationCashBoxes"
                                                          style="width:100%;margin-left:8pt;display:block;position:relative;left:auto;top:auto">
                                                    <legend>&nbsp;Cash Receipt - Location Vault (ZMW)</legend>
                                                    <table style="width:100%;height:100%"
                                                           border="2"
                                                           cellspacing="10" cellpadding="0">
                                                        <tr>
                                                            <td width="150px"><label><b>Decentralized: </b></label></td>
                                                            <td width="90px">
                                                                <c:choose>
                                                                    <c:when test="${currentLocation.decentralized}">
                                                                        <label><b>Yes</b></label>
                                                                    </c:when>
                                                                    <c:otherwise>
                                                                        <label><b>No</b></label>
                                                                    </c:otherwise>
                                                                </c:choose>
                                                            </td>
                                                            <td width="10px">&nbsp;</td>
                                                            <td width="150px">&nbsp;</td>
                                                            <td width="50px">&nbsp;</td>
                                                        </tr>

                                                        <c:if test="${managesVault || module == offlineModuleName}">
                                                            <tr>
                                                                <td width="150px">
                                                                    <label><b>Branch Opening Balance:</b></label>
                                                                </td>
                                                                <td><label
                                                                ><fmt:formatNumber
                                                                        value="${openingBalance}"
                                                                        type="currency"
                                                                        currencySymbol="K"/></label>
                                                                </td>
                                                                <td>&nbsp;</td>
                                                                <td>&nbsp;</td>
                                                                <td>&nbsp;</td>

                                                            </tr>
                                                        </c:if>

                                                        <c:if test="${hasCashBox}">
                                                            <tr>
                                                                <td width="150px">
                                                                    <label><b>Cashbox Opening Balance:</b></label>
                                                                </td>
                                                                <td><label><fmt:formatNumber
                                                                        value="${cashBoxOpeningBalance}"
                                                                        type="currency"
                                                                        currencySymbol="K"/></label>
                                                                </td>
                                                                <td>&nbsp;</td>
                                                                <td>&nbsp;</td>
                                                                <td>&nbsp;</td>

                                                            </tr>

                                                            <tr>
                                                                <td>
                                                                    <label><b>Cashbox Available cash:</b> </label>
                                                                    <input type="hidden" id="locationCash" value="<fmt:formatNumber
                                                    value="${cashBoxBalance}"
                                                    type="currency"
                                                    currencySymbol="K"
                                                    />"/>
                                                                </td>
                                                                <td><label
                                                                        id="availableCash"><fmt:formatNumber
                                                                        value="${cashBoxBalance}"
                                                                        type="currency"
                                                                        currencySymbol="K"/></label>
                                                                </td>
                                                                <td>&nbsp;</td>
                                                                <td>&nbsp;</td>
                                                                <td>&nbsp;</td>
                                                            </tr>

                                                        </c:if>

                                                        <c:if test="${(managesVault && !hasCashBox) || module==offlineModuleName}">
                                                            <tr>
                                                                <td>
                                                                    <label><b>Vault Available cash:</b> </label>
                                                                    <input type="hidden" id="locationCash" value="<fmt:formatNumber
                                                    value="${availableCash}"
                                                    type="currency"
                                                    currencySymbol="K"/>"/>
                                                                </td>
                                                                <td><label
                                                                        id="availableCash"><fmt:formatNumber
                                                                        value="${availableCash}"
                                                                        type="currency"
                                                                        currencySymbol="K"
                                                                /></label>
                                                                </td>
                                                                <td>&nbsp;</td>
                                                                <td>&nbsp;</td>
                                                                <td>&nbsp;</td>
                                                            </tr>
                                                        </c:if>

                                                        <c:choose>
                                                            <c:when test="${branchIsClosed}">
                                                                <tr>
                                                                    <td>&nbsp;Cash Box transfer funds out: <i>Location
                                                                        is
                                                                        closed. No Cash Receipts can take place
                                                                        today.</i>
                                                                    </td>

                                                                </tr>
                                                            </c:when>
                                                            <c:otherwise>
                                                                <c:choose>
                                                                    <c:when test="${isBranchOnline && isBackOfficeUser}">
                                                                        <tr>
                                                                            <td>&nbsp;Cash Box transfer funds out: <i>Location
                                                                                is online. Cash receipts can only be
                                                                                performed by
                                                                                the Branch Manager.</i>
                                                                            </td>
                                                                        </tr>
                                                                    </c:when>
                                                                    <c:otherwise>
                                                                        <c:choose>
                                                                            <c:when test="${isBranchOnline && isBackOfficeUser}">
                                                                                <tr>
                                                                                    <td>&nbsp;Cash Box transfer funds
                                                                                        out: <i>Location is offline.
                                                                                            Cash receipts can only be
                                                                                            performed by the Hub.</i>
                                                                                    </td>
                                                                                </tr>
                                                                            </c:when>
                                                                            <c:otherwise>
                                                                                <%--Branch is inUse, cash movements can be done--%>
                                                                                <c:choose>
                                                                                    <c:when test="${module==offlineModuleName}">
                                                                                        <c:choose>
                                                                                            <c:when test="${currentLocation.decentralized}">

                                                                                                <%--user is 'branch manager', list available consultants--%>
                                                                                                <sql:query
                                                                                                        var="locationConsultantData">
                                                                                                    SELECT tbx.availableCash,tbx.cashBoxType,u.* FROM transfers_cash_box tbx,users u
                                                                                                    WHERE u.userId = tbx.consultantId AND u.locationId = tbx.locationId
                                                                                                    AND u.active = true
                                                                                                    AND u.latest = true
                                                                                                    AND tbx.latest = true
                                                                                                    AND tbx.active = true
                                                                                                    AND tbx.locationId = ?
                                                                                                    ORDER BY firstName,lastName,cashBoxType,username;
                                                                                                    <sql:param
                                                                                                            value="${locationId}"/>
                                                                                                </sql:query>
                                                                                                <tr>
                                                                                                    <td align="left">
                                                                                                        &nbsp;
                                                                                                    </td>
                                                                                                    <td align="left">
                                                                                                        &nbsp;
                                                                                                    </td>
                                                                                                    <td align="left">
                                                                                                        Consultant
                                                                                                    </td>
                                                                                                    <td align="left">
                                                                                                        Cashbox Type
                                                                                                    </td>
                                                                                                    <td align="left">
                                                                                                        Amount
                                                                                                    </td>
                                                                                                </tr>
                                                                                                <c:forEach
                                                                                                        items="${locationConsultantData.rows}"
                                                                                                        var="consultant">
                                                                                                    <tr>
                                                                                                        <td>&nbsp;</td>
                                                                                                        <td>&nbsp;</td>
                                                                                                        <td width="150px"
                                                                                                            align="left">
                                                                                                            &nbsp;<a
                                                                                                                style="cursor: hand;"
                                                                                                                onclick="showFundReceiptForm('${consultant.firstName} ${consultant.lastName}','${consultant.cashBoxType}','${consultant.userId}');"
                                                                                                                title="Click here to receive funds from ${consultant.firstName} ${consultant.lastName}'s ${consultant.cashBoxType} cash box.">${consultant.firstName} ${consultant.lastName}</a>
                                                                                                        </td>
                                                                                                        <td align="left">${consultant.cashBoxType}</td>
                                                                                                        <td align="left">
                                                                                                            <label id="label${consultant.userId}"><fmt:formatNumber
                                                                                                                    value="${consultant.availableCash}"
                                                                                                                    type="currency"
                                                                                                                    currencySymbol="K"/> </label>
                                                                                                        </td>
                                                                                                    </tr>
                                                                                                </c:forEach>

                                                                                            </c:when>
                                                                                            <c:otherwise>
                                                                                                <sql:query
                                                                                                        var="locationConsultantData">
                                                                                                    SELECT tbx.availableCash,tbx.cashBoxType,u.* FROM transfers_cash_box tbx,users u
                                                                                                    WHERE u.userId = tbx.consultantId AND u.locationId = tbx.locationId
                                                                                                    AND u.active = true
                                                                                                    AND u.latest = true
                                                                                                    AND tbx.latest = true
                                                                                                    AND tbx.active = true
                                                                                                    AND tbx.locationId = ?
                                                                                                    ORDER BY firstName,lastName,cashBoxType,username;
                                                                                                    <sql:param
                                                                                                            value="${currentUser.locationId}"/>
                                                                                                </sql:query>
                                                                                                <c:forEach
                                                                                                        items="${locationConsultantData.rows}"
                                                                                                        var="consultant">
                                                                                                    <tr>
                                                                                                        <td>&nbsp;</td>
                                                                                                        <td>&nbsp;</td>
                                                                                                        <td align="left">
                                                                                                            &nbsp;
                                                                                                            <label title="Location not under decentralized cash management">${consultant.firstName} ${consultant.lastName}</label>
                                                                                                        </td>
                                                                                                        <td>${consultant.cashBoxType}</td>
                                                                                                        <td><label
                                                                                                                id="label${consultant.userId}"><fmt:formatNumber
                                                                                                                value="${consultant.availableCash}"
                                                                                                                type="currency"
                                                                                                                currencySymbol="K"/> </label>
                                                                                                        </td>
                                                                                                    </tr>
                                                                                                </c:forEach>
                                                                                            </c:otherwise>
                                                                                        </c:choose>
                                                                                    </c:when>
                                                                                </c:choose>
                                                                            </c:otherwise>
                                                                        </c:choose>
                                                                    </c:otherwise>
                                                                </c:choose>
                                                            </c:otherwise>
                                                        </c:choose>

                                                        <c:if test="${module ==offlineModuleName}">
                                                            <tr>
                                                                <td>
                                                                    <label><b>Branch Total cash:</b></label>
                                                                    <input type="hidden" id="locationTotalCash" value="<fmt:formatNumber
                                                    value="${vaultBalance}"
                                                    type="currency"
                                                    currencySymbol="K"/>"/>
                                                                </td>
                                                                <td><label
                                                                        id="totalCash"><fmt:formatNumber
                                                                        value="${vaultBalance}"
                                                                        type="currency"
                                                                        currencySymbol="K"/></label></td>
                                                            </tr>
                                                        </c:if>

                                                    </table>
                                                </fieldset>
                                            </td>

                                            <td class="specialTD" id="sep" style="display:none;" align="right"
                                                width="10px">&nbsp;
                                            </td>
                                            <!-- Adjustment Form -->
                                            <td>

                                                <c:if test="${module==offlineModuleName}">
                                                    <fieldset id="fundAllocationForm"
                                                              style="vertical-align:top;width:auto;height:auto;margin-left:8pt;display:none">
                                                        <legend><label id="consultantName"></label></legend>

                                                        <div style="min-height:400px;height:auto;vertical-align:top;">
                                                            <table width="100%"
                                                                   style="vertical-align:top;min-height:400px;"
                                                                   cellpadding="2" cellspacing="2">
                                                                <tr style="height:20px">
                                                                    <td style="vertical-align:top;">
                                                                        <table>
                                                                            <tr>
                                                                                <td width="100px" align="right">
                                                                                    <label for="cashboxBalance"><font
                                                                                            size="1" face="Tahoma"><b>Available
                                                                                        Cash: </b></font></label>
                                                                                </td>
                                                                                <td width="100px" align="left">
                                                                                    <label id="cashboxBalance"><font
                                                                                            size="1"
                                                                                            face="Tahoma"><b><fmt:formatNumber
                                                                                            type="currency"
                                                                                            currencySymbol="K"
                                                                                            value="0.00"/> </b></font></label>
                                                                                    <input type="hidden" id="cashBoxAmt"
                                                                                           name="cashBoxAmt"/>
                                                                                    <input type="hidden"
                                                                                           id="consultantId"
                                                                                           name="consultantId"/>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </td>
                                                                </tr>
                                                                <tr style="height:2px">
                                                                    <td>
                                                                        <table width="100%">
                                                                            <tr>
                                                                                <td class="specialBottomLine">&nbsp;
                                                                                    &nbsp;
                                                                                </td>
                                                                            </tr>
                                                                            <tr>
                                                                                <td>
                                                                                    &nbsp; &nbsp; &nbsp; <label><strong>Pending
                                                                                    Injections</strong></label>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </td>
                                                                </tr>

                                                                <tr style="height:200px;">
                                                                    <td valign="bottom">
                                                                            <%--Shows a list of proposed cash injections--%>
                                                                        <table cellspacing="4" id="proposedInjections">

                                                                        </table>
                                                                    </td>
                                                                </tr>
                                                                <tr style="height:2px">
                                                                    <td>
                                                                        <table width="100%">
                                                                            <tr>
                                                                                <td class="specialBottomLine">&nbsp;
                                                                                    &nbsp;
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </td>
                                                                </tr>
                                                                <tr style="height:40px;">
                                                                    <td>
                                                                        <table>

                                                                            <tr id="input">
                                                                                <td align="right">
                                                                                    <label for="receiptAmount"><font
                                                                                            size="1"
                                                                                            face="Tahoma"><b>Amount:&nbsp;&nbsp;</b><em><font
                                                                                            color="red">*</font></em></font></label>
                                                                                </td>
                                                                                <td colspan="2">
                                                                                    <input tabindex="1" type="text"
                                                                                           class="textfield_effect"
                                                                                           id="receiptAmount"
                                                                                           name="receiptAmount"
                                                                                           onfocus="highlight(event);"
                                                                                           onblur="highlight(event);this.value = formatCurrency(this.value);"
                                                                                           onkeypress="return ensureNumeric(this);"

                                                                                           size="30" value="0.00"
                                                                                           onclick="this.value='';"
                                                                                           maxlength="50"
                                                                                           style="width:180px"/>

                                                                                </td>
                                                                                <td align="left"><label>&#060;
                                                                                    &nbsp;</label>

                                                                                    <label
                                                                                            id="availableBalance"><font
                                                                                            size="1"
                                                                                            face="Tahoma"><b><fmt:formatNumber
                                                                                            value="${cashBoxBalance}"
                                                                                            type="currency"
                                                                                            currencySymbol="K"/> </b></font></label>
                                                                                </td>
                                                                            </tr>

                                                                            <tr id="commands">
                                                                                <td>&nbsp;</td>
                                                                                <td align="center">
                                                                                    <input type="submit"
                                                                                           id="btnReceiveCash"
                                                                                           name="btnReceiveCash"
                                                                                           value="Receive Cash"
                                                                                           style="width:75px"
                                                                                           onclick="processCashReceipt();"/>

                                                                                    <input type="submit" id="btnCancel"
                                                                                           name="btnCancel"
                                                                                           value="Close"
                                                                                           style="width:75px"
                                                                                           onclick="hideForm('fundAllocationForm');"/>
                                                                                </td>
                                                                            </tr>
                                                                            <tr>
                                                                                <td align="center" colspan="2">
                                                                                    <label id="responseMessage"></label>
                                                                                </td>
                                                                            </tr>

                                                                        </table>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                                <%--<hr/>--%>
                                                        </div>

                                                    </fieldset>
                                                </c:if>
                                            </td>

                                            <td class="specialTD" id="sep1" style="display:none;" align="right"
                                                width="10px">&nbsp;
                                            </td>

                                            <td>
                                                <div id="cashBoxSummary" style="display:none">
                                                    <table>
                                                        <tr>
                                                            <td align="center" valign="middle" id="cashBoxDrillDown">
                                                                <fieldset style="width:auto;margin-left:8pt;">
                                                                    <legend><label id="drillDownTitle"></label></legend>
                                                                    <table cellspacing="5">
                                                                        <tr>
                                                                            <td width="150px"><label>Starting
                                                                                Balance:</label></td>
                                                                            <td><label id="startingBalance"></label>
                                                                            </td>
                                                                        </tr>
                                                                        <tr>
                                                                            <td width="150px"><label>Transfer
                                                                                In:</label></td>
                                                                            <td><label id="cashInjection"></label></td>
                                                                        </tr>
                                                                        <tr>
                                                                            <td width="150px"><label>Cash In:</label>
                                                                            </td>
                                                                            <td><label id="cashIn"></label></td>
                                                                        </tr>
                                                                        <tr>
                                                                            <td width="150px"><label>Cash Out:</label>
                                                                            </td>
                                                                            <td><label id="cashOut"></label></td>
                                                                        </tr>
                                                                        <tr>
                                                                            <td width="150px"><label>Transfer
                                                                                Out:</label></td>
                                                                            <td><label id="cashReceipt"></label></td>
                                                                        </tr>
                                                                        <tr>
                                                                            <td width="150px"><label>Reversals:</label>
                                                                            </td>
                                                                            <td><label id="reversals"></label></td>
                                                                        </tr>
                                                                        <tr>
                                                                            <td width="150px">
                                                                                <label>Cancellations:</label></td>
                                                                            <td><label id="cancellations"></label></td>
                                                                        </tr>
                                                                        <tr>
                                                                            <td width="150px"><label
                                                                                    class="cashClassification">Cash On
                                                                                Hand:</label>
                                                                            </td>
                                                                            <td><label id="cashOnHand"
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
                                        </tr>
                                    </table>
                                    <br/>

                                </td>
                            </tr>
                            <tr>
                                <td>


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