<%@ page import="com.mps.transfers.Constants" %>
<%@ page import="com.mps.transfers.domain.business.interfaces.AddressControllerInterface" %>
<%@ page import="com.mps.transfers.domain.business.interfaces.FundsControllerInterface" %>
<%@ page import="com.mps.transfers.domain.business.interfaces.SecurityControllerInterface" %>
<%@ page import="com.mps.transfers.domain.model.enums.CashBoxType" %>
<%@ page import="com.mps.transfers.domain.model.enums.CashManagementRequestType" %>
<%@ page import="com.mps.transfers.domain.model.enums.VaultTransactionType" %>
<%@ page import="com.mps.transfers.domain.model.persistence.DatabaseConnector" %>
<%@ page import="com.mps.transfers.security.web.views.Location" %>
<%@ page import="com.mps.transfers.security.web.views.Role" %>
<%@ page import="com.mps.transfers.security.web.views.User" %>
<%@ page import="com.mps.transfers.spring.SpringApplicationContext" %>
<%@ page import="com.mps.util.CurrencyFormatter" %>
<%@ page import="org.hibernate.Session" %>
<%@ page import="java.sql.*" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="util" uri="mps-util" %>

<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<util:noCache/>

<%
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    Location currentLocation = null;

    boolean isMobileEnabled = false;
    boolean managesVault = false;

//    Boolean isCentralUser = false;
    Boolean currentUserCanInject = false;
    boolean branchIsClosed = false;
    boolean isBranchOnline = false;

    boolean isBranchManager = false;
    boolean isBackOfficeUser = false;
    boolean isConsultant = false;

    Session hbmSession = null;
    Connection connection = null;
    Statement statement = null;
    ResultSet resultSet = null;

    Double maxAdjustmentAmt = Double.valueOf("0");
    Double vaultBalance = Double.valueOf("0");
    Double inBranchCashBoxBalance = Double.valueOf("0");
    Double mobileCashBoxBalance = Double.valueOf("0");
    Double openingBalance = Double.valueOf("0");
    Double cashBoxOpeningBalance = Double.valueOf("0");
    String module = "";
    long locationId = -1;
    String offlineModuleName = Constants.MODULE_OFFLINE;

    try {

        connection = DatabaseConnector.getConnection();

        Role currentRole = currentUser.getRole();
        if (currentRole != null && currentRole.getRoleId() > 0) {
            isConsultant = currentRole.isCashBoxRequired();
            managesVault = currentRole.isManagesVault();
        }

        FundsControllerInterface fundsController = (FundsControllerInterface) SpringApplicationContext.getApplicationContext().getBean("fundsController");
        AddressControllerInterface addressController = (AddressControllerInterface) SpringApplicationContext.getApplicationContext().getBean("addressController");
        SecurityControllerInterface securityController = (SecurityControllerInterface) SpringApplicationContext.getApplicationContext().getBean("securityController");

        module = request.getParameter("module");
        module = (module != null ? module : "");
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
        boolean currentRoleManagesCashBox = currentUser.currentRoleManagesCashBox();
        boolean branchHead = currentUser.isManager();

        if (currentUser.isCentralUser()) {
            isBackOfficeUser = true;
        } else {
            if ((managesVault || branchHead) || !currentRoleManagesCashBox) {
                isBranchManager = true;
            } else {
                if (currentRoleManagesCashBox) {
                    isConsultant = true;
                }
            }
        }


        isBranchOnline = securityController.isBranchOnline(locationId);
        /*first thing's first, has the branch closed?*/
        branchIsClosed = fundsController.isBranchClosed(locationId);


        //Calculate the available cash. This is the branch total less the sum of the consultants cashBoxes.
        //if the current user is a lead consultant, the available cash is their cash box available cash

        vaultBalance = fundsController.getFundsAtLocation(locationId);

        if (isConsultant) {

            cashBoxOpeningBalance = fundsController.getCashBoxOpeningBalance(currentUser.getUserId(), new Date(System.currentTimeMillis()), CashBoxType.BRANCH);
            inBranchCashBoxBalance = fundsController.getFundsAtCashBox(currentUser.getUserId(), CashBoxType.BRANCH);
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

        } else if (isConsultant) {

            maxAdjustmentAmt = inBranchCashBoxBalance;
        }

        String openingBalanceQuery = "SELECT availableCash FROM transfers_vault " +
                "WHERE locationId = " + locationId + " AND DATE(transactionTime) = DATE(NOW()) AND transactionReference = '" + VaultTransactionType.OPENING_BALANCE.toString() + "';";

        statement = connection.createStatement();
        resultSet = statement.executeQuery(openingBalanceQuery);

        while (resultSet.next()) {
            openingBalance = resultSet.getDouble("availableCash");
        }


        pageContext.setAttribute("availableCashFormatted", CurrencyFormatter.format(maxAdjustmentAmt));
        pageContext.setAttribute("cashBoxBalanceFormatted", CurrencyFormatter.format(inBranchCashBoxBalance));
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
    pageContext.setAttribute("isConsultant", isConsultant);
    pageContext.setAttribute("locationId", locationId);
    pageContext.setAttribute("module", module);
    pageContext.setAttribute("offlineModuleName", offlineModuleName);
    pageContext.setAttribute("currentLocation", currentLocation);
    pageContext.setAttribute("isConsultant", isConsultant);
    pageContext.setAttribute("isMobileEnabled", isMobileEnabled);
    pageContext.setAttribute("managesVault", managesVault);
    pageContext.setAttribute("currentUser", currentUser);
//    pageContext.setAttribute("isCentralUser", isCentralUser);
    pageContext.setAttribute("branchIsClosed", branchIsClosed);
    pageContext.setAttribute("availableCash", maxAdjustmentAmt);
    pageContext.setAttribute("vaultBalance", vaultBalance);
    pageContext.setAttribute("inBranchCashBoxBalance", inBranchCashBoxBalance);
    pageContext.setAttribute("openingBalance", openingBalance);
    pageContext.setAttribute("cashBoxOpeningBalance", cashBoxOpeningBalance);
    pageContext.setAttribute("TRANSFER_OUT", CashManagementRequestType.CONSULTANT_VAULT_TRANSFER_OUT);
    pageContext.setAttribute("TRANSFER_IN", CashManagementRequestType.CONSULTANT_VAULT_TRANSFER_IN.getType());
%>

<c:set var="decimalNumbers" value="2"/>
<c:set var="currencyFormat" value="###,###.00"/>

<html>
<head><title>Cash Injection</title>

    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlx.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/windows/codebase/skins/dhtmlxwindows_dhx_skyblue.css"/>">

    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.js"/>"></script>

    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/WindowTracking.js"/>"></script>
    <script type="text/javascript" language="javascript"
            src="<c:url value="/javascript/ToolsGlobalInclude.js"/>"></script>


    <script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>

    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/scripts.js"/>"></script>
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/submission.js"/>"></script>
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/NumberToWords.js"/>"></script>
    <script type="text/javascript" language="javascript"
            src="<c:url value="/javascript/String.prototype.currencyFormat.js"/>"></script>

    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/Alerts.js"/>"></script>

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

        .specialUnderLine {
            border-top-color: #96c4ec;
            border-top-style: solid;
            border-top-width: 1px;
        }

        .contexticon {
            border-right: 1px #9CBEE7 solid;
        }

        .firstindent:first-line {
            margin-left: 1.5em;
        }

        .blinkytext {
            font-family: Verdana;
            font-size: 1.2em;
            text-decoration: blink;
            font-style: normal;
            font-weight: bold;
            color: #b22222;
        }

        .dynamicDiv {
            width: 200px;
            height: 100px; /*border: solid 1px #c0c0c0l;*/
            /*background-color: #e1e1e1;*/
            font-family: Verdana;
            color: #000;
            padding: 5px;

        }

    </style>

    <script type="text/javascript">
        var alertpath = '<c:url value="/Dialogs/SystemDialog.jsp"/>';
        var myId = 'someid';
        var dhxWindow, dhxWin;
        window.onunload = new Function("closeWins();");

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
            if (${module == offlineModuleName}) {
                tempProcessForm = processCashInjection;
            }
            else {

                tempProcessForm = processForm;
            }
        }

        function tempProcessForm() {

        }

        function processForm(btn) {
            document.getElementById('commands').disabled = true;
            var locationCash = document.getElementById("locationCash").value;
            var amountRequested;
            var objAmountRequested;
            var targetLogTable;
            var consultantId;

            if (${isConsultant && !managesVault}) {
                //User is a 'consultant'
                objAmountRequested = document.getElementById("transferOutAmt");
                amountRequested = objAmountRequested.value;
                targetLogTable = 'proposedTransferIn';
                consultantId = '${currentUser.userId}';

            } else if (${managesVault}) {
                //User is a 'branch manager'
                if (btn == 'btnInjectCash') {
                    objAmountRequested = document.getElementById("injectionAmount");
                    amountRequested = objAmountRequested.value;
                    targetLogTable = 'proposedInjections';
                    consultantId = document.getElementById("consultantId").value;
                }
            }

            if (amountRequested <= 0) {
                alert('Please enter transfer amount greater than 0.');
                objAmountRequested.focus();
                return false;
            }


            var dif = locationCash - amountRequested;
            if (dif < 0) {
                alert('Please enter an amount not greater than ' + formatCurrency(locationCash));
                return false;
            }

            var cashSource = document.getElementById('cashSource').value;
            var targetCashBox = document.getElementById('cashDestination').value;

            var url = "<c:url value="actionSubmitRequest.jsp"/>?cashBoxType=" + targetCashBox + "&consultantId=" + consultantId + "&locationId=${locationId}&amountRequested=" + amountRequested + "&cashSource=" + cashSource;

            makeServerCall2(url, consultantId, targetLogTable);

            processForm = blockIt();
            //    loadPendingRequests(consultantId, targetLogTable);
            return false;
        }


        function processCashInjection(btn) {
            processCashInjection = blockIt();
            if (${module == offlineModuleName}) {

                document.getElementById('commands').disabled = true;

                var locationCash = document.getElementById("locationCash").value;
                var amountRequested;
                var objAmountRequested;
                var targetLogTable;
                var consultantId;
                var cashBoxType;

                objAmountRequested = document.getElementById("injectionAmount");
                amountRequested = objAmountRequested.value;
                targetLogTable = 'proposedInjections';
                consultantId = document.getElementById("consultantId").value;
                cashBoxType = document.getElementById("cashBoxType").value;

//        locationCash = removeDecimalZero(locationCash);
//        amountRequested = removeDecimalZero(amountRequested);

                if (amountRequested <= 0) {
                    alert('Please enter transfer amount.');
                    objAmountRequested.focus();
                    return false;
                }

                var dif = locationCash - amountRequested;

                if (dif < 0) {
                    alert('Please enter an amount not greater than ' + formatCurrency(locationCash));
                    return false;
                }

                var url = "<c:url value="actionInjectCash.jsp"/>?cashBoxType=" + cashBoxType + "&consultantId=" + consultantId + "&injectionAmount=" + amountRequested;

                makeServerCall2(url, consultantId, targetLogTable);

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

        function setCashboxBalances(injectionAmt) {
            var locationCash = document.getElementById("locationCash").value;
            var cashBoxAmt = document.getElementById("cashBoxAmt").value;

            locationCash = removeDecimalZero(locationCash);
            cashBoxAmt = removeDecimalZero(cashBoxAmt);
            injectionAmt = removeDecimalZero(injectionAmt);

            var newCashBoxAmt = Number(cashBoxAmt) + Number(injectionAmt);
            var newLocationCash = locationCash - unformatCurrency(injectionAmt);

            if (newLocationCash < 0) {
                document.getElementById("cashboxBalance").innerHTML = "<font color='red'>" + ((newCashBoxAmt != 0) ? formatCurrency(newCashBoxAmt) : "0.00") + "</font>";
                document.getElementById("vaultBalance").innerHTML = "<font color='red'>" + ((newLocationCash != 0) ? formatCurrency(newLocationCash) : "0.00") + "</font>";

                document.getElementById("btnInjectCash").disabled = true;
            }
            else {
                document.getElementById("cashboxBalance").innerHTML = "" + ((newCashBoxAmt != 0) ? formatCurrency(newCashBoxAmt) : "0.00");
                document.getElementById("vaultBalance").innerHTML = "" + ((newLocationCash != 0) ? formatCurrency(newLocationCash) : "0.00");

                document.getElementById("btnInjectCash").disabled = false;
            }
        }

        function toggle(src) {
            var codeFrame = document.getElementById(src);
            if (codeFrame != null) {
                var newState = (codeFrame.style.display == "none") ? "block" : "none";
                codeFrame.style.display = newState;
            }
        }

        function formatCurrency(amount) {

            return roundNumber(amount, 2);
        }

        function showFundAllocationForm(cashBoxOwner, consultantId, cashBoxType) {

            var commands = document.getElementById('commands');
            document.getElementById('input').style.display = 'block';
            commands.style.display = "block";
            commands.disabled = false;

            document.getElementById('responseMessage').innerHTML = '';
            document.getElementById("sep").style.display = "block";
            document.getElementById("fundAllocationForm").style.display = "block";
            document.getElementById("consultantName").innerHTML = "<b>" + cashBoxOwner + "</b>'s " + cashBoxType + " Cashbox (ZMW)";
            document.getElementById("consultantId").value = consultantId;
            document.getElementById("injectionAmount").value = "0.00";
            document.getElementById("cashBoxType").value = cashBoxType;
            document.getElementById("cashDestinationDisplay").innerHTML = cashBoxType;
            document.getElementById("cashDestination").value = cashBoxType;
            deleteRequestRows('proposedInjections');
            var url = "<c:url value="actionAvailableAmts.jsp"/>?cashBoxType=" + cashBoxType + "&consultantId=" + consultantId + "&locationId=${locationId}&module=${param.module}";
            makeServerCall(url, consultantId);

            processForm = tempProcessForm;

        }


        function showReceiptBookForm(agentId, agentName) {
            document.getElementById("sep1").style.display = "block";
            document.getElementById("receiptBookManagementForm").style.display = "block";

            document.getElementById('agentId').value = agentId;

            document.getElementById('agentAssignedBookHeader').innerHTML = '<b>' + agentName + '</b>\'s Assigned Receipt Books';

            loadBookAssignments(agentId);

            loadAvailableBooks();

            clearAssignmentForm();

            checkAvailableReceipts(agentId);
        }

        function loadBookAssignments(agentId) {
            var url = "<c:url value="actionLoadAssignedBooks.jsp"/>?agentId=" + agentId;
            var ajaxRequest = GetBrowserXMLHttpRequest();

            deleteRequestRows('bookAssignments');
            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function () {
                if (ajaxRequest.readyState == 4) {
                    var response = ajaxRequest.responseText;
                    response = response.trimAll();


                    var table = document.getElementById('bookAssignments');
                    deleteRequestRows('bookAssignments');

                    var rows = response.split('#');
                    if (rows != null && rows.length > 0) {
                        for (var i = 0; i < rows.length; i++) {
                            var dataRow = rows[i];
                            var columns = dataRow.split('|');
                            if (columns != null && columns.length > 1) {
                                var assignmentId = columns[0];
                                var bookSerialNumber = columns[1];
                                var startPage = columns[2];
                                var endPage = columns[3];
                                var issuedCount = columns[4];
                                var availableCount = columns[5];

                                //Add row to the table
                                var rowCount = table.rows.length;
                                var row = table.insertRow(rowCount);

                                var cell1 = row.insertCell(0);
                                cell1.id = bookSerialNumber;
                                cell1.innerHTML = "<a style='cursor:hand;' title='Click here to view book summary' onclick=displayBookSummary('" + bookSerialNumber + "')>" + bookSerialNumber + " </a>";

                                rowCount = table.rows.length;
                                var divRow = table.insertRow(rowCount);
                                divRow.id = 'div_rw_' + bookSerialNumber;
                                divRow.style.display = "none";
                                var divCell = divRow.insertCell(0);
                                var divElement = document.createElement("div");

                                divElement.id = 'div_' + bookSerialNumber;

                                divElement.style.margin = "0px auto";
                                divElement.className = "dynamicDIV";
                                divElement.innerHTML = "<table> <tr><td>Start Page</td><td>: &nbsp; " + startPage + "</td></tr>" +
                                    "<tr><td>End Page</td><td>: &nbsp; " + endPage + "</td></tr>" +
                                    "<tr><td>Issued</td><td>: &nbsp; " + issuedCount + "</td></tr>" +
                                    "<tr><td>Available</td><td>: &nbsp; " + availableCount + "</td></tr>" +
                                    "<tr><td><a style='cursor:hand;' onclick=viewReceiptBookStatus('" + bookSerialNumber + "'); title='Click here to view receipt book' > View Book  <a/></td><td>&nbsp;</td></tr>" +
                                    "<tr><td><a style='cursor:hand;' onclick=revokeAssignment('" + assignmentId + "'); id=revoke" + bookSerialNumber + " title='Click here to claim book' > Reclaim Book <a/></td><td>&nbsp;</td></tr>" +
                                    "</table>";

                                divCell.appendChild(divElement);

                            }
                        }
                    }
                }
            };
            ajaxRequest.open("GET", url, true);
            ajaxRequest.send(null);
        }

        function revokeAssignment(assignmentId) {

            var msg = "Do you wish to claim this book?";
            if (alertDlg(alertpath, 'dvuQuestion', msg, 400, 150, 'dvuYesNo', "", true) == 'yes') {
                //proceed
                var url = "<c:url value="actionRevokeReceiptBookAssignment.jsp"/>?assignmentId=" + assignmentId;
                var ajaxRequest = GetBrowserXMLHttpRequest();

                // Create a function that will receive data sent from the server
                ajaxRequest.onreadystatechange = function () {
                    if (ajaxRequest.readyState == 4) {
                        var response = ajaxRequest.responseText;
                        response = response.trimAll();

                        var responseColumns = response.split('|');

                        if (responseColumns.length > 1) {
                            var code = responseColumns[0];
                            var msg = responseColumns[1];

                            if (code == 0) {
                                var bookSerialNumber = responseColumns[2];
                                document.getElementById('revoke' + bookSerialNumber).style.display = 'none';
                                document.getElementById('assignmentStatus' + bookSerialNumber).innerHTML = 'No';
                            }
                            else {
                                alertDlg(alertpath, 'dvuExclamation', msg, 350, 160, 'dvuOKOnly');
                            }
                        }
                    }
                };
                ajaxRequest.open("GET", url, true);
                ajaxRequest.send(null);
            }

        }

        function displayBookSummary(bookSerialNumber) {
            var div_row = document.getElementById('div_rw_' + bookSerialNumber);

            if (div_row != null) {
                if (div_row.style.display == 'none') {
                    div_row.style.display = 'block';
                }
                else {
                    div_row.style.display = 'none'
                }
            }

        }

        function viewActionOptions(bookSerialNumber) {

            var url = "<c:url value="actionCanRevokeReceiptBookAssignment.jsp"/>?bookSerialNumber=" + bookSerialNumber;
            var ajaxRequest = GetBrowserXMLHttpRequest();

            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function () {
                if (ajaxRequest.readyState == 4) {
                    var response = ajaxRequest.responseText;
                    response = response.trimAll();

                    var responseColumns = response.split('|');

                    if (responseColumns.length > 1) {
                        var code = responseColumns[0];
                        var isBookOpen = responseColumns[1];

                        if (code == 0) {
                            if (isBookOpen == 'true') {
                                document.getElementById('revoke' + bookSerialNumber).style.display = 'block';
                            }
                        }
                    }

                }
            };
            ajaxRequest.open("GET", url, true);
            ajaxRequest.send(null);
        }

        function loadTransferReceipts(bookSerialNumber) {
            var url = "<c:url value="actionLoadTransferReceipts.jsp"/>?bookSerialNumber=" + bookSerialNumber;
            var ajaxRequest = GetBrowserXMLHttpRequest();

            document.getElementById('receiptUsedPages').style.display = 'block';

            deleteRequestRows('transferReceipts');
            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function () {
                if (ajaxRequest.readyState == 4) {
                    var response = ajaxRequest.responseText;
                    response = response.trimAll();

                    var table = document.getElementById('transferReceipts');
                    deleteRequestRows('transferReceipts');

                    var header = table.insertRow(0);
                    var hCell1 = header.insertCell(0);
                    hCell1.width = 120;
                    hCell1.innerHTML = "<b>Page Number </b>";
                    var hCell2 = header.insertCell(1);
                    hCell2.innerHTML = "<b>Transfer Number</b>";

                    var rows = response.split('#');
                    if (rows != null && rows.length > 0) {
                        for (var i = 0; i < rows.length; i++) {
                            var dataRow = rows[i];
                            var columns = dataRow.split('|');
                            if (columns != null && columns.length > 1) {
                                var receiptId = columns[0];
                                var pageSerialNumber = columns[1];
                                var bookSerialNumber = columns[2];
                                var transferNumber = columns[3];

                                //Add row to the table
                                var rowCount = table.rows.length;
                                var row = table.insertRow(rowCount);

                                var cell1 = row.insertCell(0);
                                cell1.id = bookSerialNumber;
                                cell1.innerHTML = "<a style='cursor:hand;' >" + pageSerialNumber + "</a>";
                                //                        cell1.innerHTML = "<a style='cursor:hand;' onclick=loadTransferReceipts(" + bookSerialNumber + ")>" + bookSerialNumber + "</a>";


                                var cell2 = row.insertCell(1);
                                cell2.innerHTML = '' + transferNumber + '';

                            }
                        }
                    }
                }
            };
            ajaxRequest.open("GET", url, true);
            ajaxRequest.send(null);
        }

        function loadAvailableBooks() {
            var url = "<c:url value="actionLoadAvailableBooks.jsp"/>";
            var ajaxRequest = GetBrowserXMLHttpRequest();

            document.getElementById('receiptBookAssignmentFieldSet').style.display = 'block';

            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function () {
                if (ajaxRequest.readyState == 4) {
                    var response = ajaxRequest.responseText;
                    response = response.trimAll();

                    var availableBooks = document.getElementById('availableBooks');
                    availableBooks.options.length = 0;

                    availableBooks.options[0] = new Option('Select Book', 0, true, true);
                    var rows = response.split('#');
                    if (rows != null && rows.length > 0) {
                        for (var i = 0; i < rows.length; i++) {

                            var dataRow = rows[i];
                            var columns = dataRow.split('|');
                            if (columns != null && columns.length > 1) {
                                var bookId = columns[0];
                                var bookSerialNumber = columns[1];

                                availableBooks.options[i + 1] = new Option(bookSerialNumber, bookId, false, false);
                            }
                        }
                    }
                }
            };
            ajaxRequest.open("GET", url, true);
            ajaxRequest.send(null);
        }

        function displayBookInfo() {
            var bookId = document.getElementById('availableBooks').value;
            if (bookId > 0) {
                var url = "<c:url value="actionViewReceiptBookInfo.jsp"/>?bookId=" + bookId;
                var ajaxRequest = GetBrowserXMLHttpRequest();

                // Create a function that will receive data sent from the server
                ajaxRequest.onreadystatechange = function () {
                    if (ajaxRequest.readyState == 4) {
                        var response = ajaxRequest.responseText;
                        response = response.trimAll();

                        var responseColumns = response.split('|');
                        if (responseColumns.length > 1) {
                            document.getElementById('bookMetaInfo').style.display = 'block';
                            document.getElementById('assignmentCommands').style.display = 'block';

                            var serialNumber = responseColumns[0];
                            var startPage = responseColumns[1];
                            var endPage = responseColumns[2];
                            var issuedCount = responseColumns[3];
                            var availableCount = responseColumns[4];
                            var isActive = responseColumns[5];

                            document.getElementById('bookSerialNumber').innerHTML = serialNumber;
                            document.getElementById('bookStartPage').innerHTML = startPage;
                            document.getElementById('bookEndPage').innerHTML = endPage;
                            document.getElementById('serialNumber').value = serialNumber;
                            document.getElementById('issuedReceiptCount').innerHTML = issuedCount;
                            document.getElementById('availableReceiptCount').innerHTML = availableCount;

                        }

                    }
                };
                ajaxRequest.open("GET", url, true);
                ajaxRequest.send(null);
            }
            else {

                document.getElementById('bookSerialNumber').innerHTML = '';
                document.getElementById('bookStartPage').innerHTML = '';
                document.getElementById('bookEndPage').innerHTML = '';

                document.getElementById('bookMetaInfo').style.display = 'none';
                document.getElementById('assignmentCommands').style.display = 'none';
            }

        }

        function assignReceiptBook() {
            var bookId = document.getElementById('availableBooks').value;
            if (bookId > 0) {
                //parent is sub_cash_management
                parent.receiptBookAssignmentProgressBarOn();
                //document.getElementById('assignmentResponse').innerHTML = '<font color="green">Please wait. Your request is being processed.</font>';
                var agentId = document.getElementById('agentId').value;
                var url = "<c:url value="actionAssignReceiptBook.jsp"/>?bookId=" + bookId + "&agentId=" + agentId;
                var ajaxRequest = GetBrowserXMLHttpRequest();

                // Create a function that will receive data sent from the server
                ajaxRequest.onreadystatechange = function () {
                    if (ajaxRequest.readyState == 4) {
                        var response = ajaxRequest.responseText;
                        response = response.trimAll();

                        var responseColumns = response.split('|');
                        if (responseColumns.length > 1) {

                            var code = responseColumns[0];
                            var msg = responseColumns[1];

                            if (code == 0) {
                                document.getElementById('bookMetaInfo').disabled = true;
                                document.getElementById('assignmentCommands').disabled = true;
                            } else {

                            }
                            document.getElementById('assignmentResponse').innerHTML = msg;

                        }
                        //Parent is sub_cash_management
                        parent.receiptBookAssignmentProgressBarOff();
                    }
                };
                ajaxRequest.open("GET", url, true);
                ajaxRequest.send(null);
            }
            else {

                document.getElementById('assignmentResponse').innerHTML = '<font color="red">Invalid book id.</font>';
            }
        }

        function checkAvailableReceipts(agentId) {
            var url = "<c:url value="actionCheckAvailableTransferReceipts.jsp"/>?agentId=" + agentId;
            var ajaxRequest = GetBrowserXMLHttpRequest();

            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function () {
                if (ajaxRequest.readyState == 4) {
                    var response = ajaxRequest.responseText;
                    response = response.trimAll();

                    var responseColumns = response.split('|');

                    if (responseColumns.length > 1) {

                        var code = responseColumns[0];
                        var msg = responseColumns[1];

                        var assignmentHeader = document.getElementById('agentBookAssignmentHeader');
                        if (code == 1) {

                            assignmentHeader.style.color = 'red';
                            assignmentHeader.style.fontWeight = "bold";
                            /*document.getElementById('warningFrame').style.display = 'block';
                             var warningBoard = document.getElementById('warningBoard');
                             warningBoard.innerHTML = msg;*/

                        } else {
                            assignmentHeader.style.color = 'black';
                            assignmentHeader.style.fontWeight = "normal";
                            /*document.getElementById('warningFrame').style.display = 'none';
                             document.getElementById('warningBoard').innerHTML = '';*/
                        }

                    }

                }
            };
            ajaxRequest.open("GET", url, true);
            ajaxRequest.send(null);
        }

        function clearAssignmentForm() {

            var bookInfo = document.getElementById('bookMetaInfo');
            var commands = document.getElementById('assignmentCommands');
            document.getElementById('warningFrame').style.display = 'none';

            bookInfo.disabled = false;
            bookInfo.style.display = 'none';
            commands.disabled = false;
            commands.style.display = 'none';
            document.getElementById('assignmentResponse').innerHTML = '';
            document.getElementById('warningBoard').innerHTML = '';

        }

        function showTransferInForm() {

            deleteRequestRows('proposedTransferIn');

            var cmds = document.getElementById('commands');
            document.getElementById('input').style.display = 'block';
            cmds.style.display = "block";
            cmds.disabled = false;

            document.getElementById("sep").style.display = "block";
            document.getElementById("transferInForm").style.display = "block";

            loadPendingRequests('${currentUser.userId}', 'proposedTransferIn');
            processCashInjection = tempProcessForm;

        }

        function viewReceiptBookStatus(bookSerialNumber) {
            //    closeWindow();

            dhxWindow = new dhtmlXWindows();
            var targetUrl = 'viewAvailableTransferReceipts.jsp?bookSerialNumber=' + bookSerialNumber;
            var title = 'Book Transfer Receipts[' + bookSerialNumber + ']';

            dhxWin = dhxWindow.createWindow("newWindow", 500, 50, 400, 400);
            dhxWin.setText(title);
            //    dhxWin.button("close").hide();
            dhxWin.button("park").hide();
            //    dhxWin.denyResize();
            dhxWin.attachURL(targetUrl);
        }

        function viewAvailableReceipts() {
            viewTransferReceiptsWindow('viewAvailableTransferReceipts.jsp', 'Book Transfer Receipts', 500, 50, 400, 400);
        }

        function viewTransferReceiptsWindow(targetUrl, title, x, y, w, h) {
            //    closeWindow();

            dhxWindow = new dhtmlXWindows();
            var bookSerialNumber = document.getElementById('serialNumber').value;
            targetUrl += '?bookSerialNumber=' + bookSerialNumber;
            title += ' [' + bookSerialNumber + ']';

            dhxWin = dhxWindow.createWindow("newWindow", x, y, w, h);
            dhxWin.setText(title);
            dhxWin.button("park").hide();
            //    dhxWin.denyResize();
            dhxWin.attachURL(targetUrl);
        }

        function closeWindow() {
            if (dhxWin != null) {
                dhxWin.close();
            }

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

                        if (${module != offlineModuleName}) {
                            var doc = document.getElementById('cashSource');
                            doc.selectedIndex = 0;
                        }

                        document.getElementById("cashboxBalance").innerHTML = "" + ((cashBoxAmt != 0) ? formatCurrency(cashBoxAmt) : "0.00");
                        document.getElementById("vaultBalance").innerHTML = "" + ((difference != 0) ? formatCurrency(difference) : "0.00");
                        document.getElementById("locationCash").value = formatCurrency(difference);
                        document.getElementById("cashBoxAmt").value = formatCurrency(cashBoxAmt);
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
                    deleteRequestRows(target);
                    //create the headers first
                    var rowCount = table.rows.length;
                    var row = table.insertRow(rowCount);

                    var cell3 = row.insertCell(0);
                    cell3.width = 140;
                    cell3.innerHTML = "<b>Type</b>";

                    var cell1 = row.insertCell(1);
                    cell1.innerHTML = "<b>Amount</b>";

                    var cell2 = row.insertCell(2);
                    cell2.width = 140;
                    cell2.innerHTML = "<b>Request Date</b>";


                    var cell4 = row.insertCell(3);
                    cell4.width = 140;
                    cell4.innerHTML = "<b>Action</b>";


                    var rows = response.split('#');
                    if (rows != null && rows.length > 0) {
                        for (var i = 0; i < rows.length; i++) {
                            var dataRow = rows[i];
                            var columns = dataRow.split('|');
                            if (columns != null && columns.length > 1) {
                                var requestId = columns[0];
                                var amountRequested = columns[1];
                                var dateRequested = columns[2];
                                var requestType = columns[3];


                                //Add row to the table
                                rowCount = table.rows.length;
                                row = table.insertRow(rowCount);
                                cell1 = row.insertCell(0);
                                //set up the table headers
                                cell1.width = 50;
                                cell1.innerHTML = requestType;

                                cell2 = row.insertCell(1);
                                cell2.width = 140;

                                cell2.innerHTML = amountRequested;

                                cell3 = row.insertCell(2);
                                cell3.width = 140;
                                cell3.innerHTML = dateRequested;

                                cell4 = row.insertCell(3);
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

        function deleteRequestRows(target) {
            try {
                var table = document.getElementById(target);
                if (table != null) {

                    while (table.hasChildNodes()) {
                        table.removeChild(table.firstChild);
                    }

                    /*var rowCount = table.rows.length;
                     for (var i = 0; i < rowCount; i++) {
                     table.deleteRow(i);
                     table.refresh();
                     }*/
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
                    if (${managesVault}) {
                        cashBoxId = document.getElementById("consultantId").value;
                        targetLogTable = 'proposedInjections';
                    }
                    else if (${isConsultant && !managesVault}) {
                        cashBoxId = ${currentUser.userId};
                        targetLogTable = 'proposedTransferIn';
                    }

                    loadPendingRequests(cashBoxId, targetLogTable);
                }
            };
            ajaxRequest.open("GET", url, true);
            ajaxRequest.send(null);
        }

        function onSourceSelected() {

            var doc = document.getElementById('cashSource');

            if (doc.value == 'Vault') {
                document.getElementById("locationCash").value = formatCurrency('${availableCash}');
                document.getElementById('vaultBalance').innerHTML = "<font size=\"1\" face=\"Tahoma\">${availableCashFormatted}</font> ";
            }
            else {
                document.getElementById("locationCash").value = formatCurrency('${inBranchCashBoxBalance}');
                document.getElementById('vaultBalance').innerHTML = "<font size=\"1\" face=\"Tahoma\">${cashBoxBalanceFormatted}</font> ";
            }
        }


    </script>
</head>
<c:url var="iconBase" value="/images"/>
<body leftmargin="8" topmargin="8" marginwidth="0" marginheight="0" onload="doOnLoad();"
      background="${iconBase}/body_white.gif" style="cursor:default;">
<input type="hidden" id="cashDestination" name="cashDestination"/>
<input type="hidden" id="cashBoxType" name="cashBoxType"/>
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
                                <td align="center"><b><c:out value="${row.locationName} (${row.city})"/></b></td>
                            </tr>
                        </table>
                    </td>
                </tr>
            </table>
            <br/>

            <table id="LocationsBox0"
                   <c:if test="${cookie.LocationsBox0.value == 1}">style="display:none"</c:if>
                   class="findercontexttableborder" width="auto" border="0" cellspacing="0" cellpadding="0">
                <tr>
                    <td>
                        <table class="findercontexttable" width="100%" border="0" cellspacing="0"
                               cellpadding="2">
                            <tr>
                                <td>
                                    <div style="overflow:auto; height:400px;width:1380px;">
                                        <table style="cursor: default;" width="100%" border="0" cellspacing="3"
                                               cellpadding="0">
                                            <tr>
                                                <td width="40%">
                                                        <%--A listing of all cashboxes held at this branch--%>
                                                    <fieldset id="locationCashBoxes"
                                                              style="width:100%;margin-left:8pt;display:block;position:relative;left:auto;top:auto">
                                                        <legend>&nbsp;Location Vault (ZMW)</legend>
                                                        <table style=" vertical-align:top; width:100%;height:200px;"
                                                               border="0"
                                                               cellspacing="10" cellpadding="0">
                                                            <tr>
                                                                <td width="200px"><label><b>Cash Management
                                                                    Decentralized: </b></label></td>
                                                                <td width="40px" align="left">
                                                                    <c:choose>
                                                                        <c:when test="${currentLocation.decentralized}">
                                                                            <label><b>Yes</b></label>
                                                                        </c:when>
                                                                        <c:otherwise>
                                                                            <label><b>No</b></label>
                                                                        </c:otherwise>
                                                                    </c:choose>
                                                                </td>
                                                                <td width="300px">&nbsp;</td>
                                                                <td width="50px">&nbsp;</td>
                                                            </tr>

                                                            <c:if test="${managesVault || module == offlineModuleName}">
                                                                <tr>
                                                                    <td width="150px">
                                                                        <label><b>Opening Balance:</b></label>
                                                                    </td>
                                                                    <td align="left"><label><fmt:formatNumber
                                                                            value="${openingBalance}"
                                                                            type="currency"
                                                                            currencySymbol="K"/></label>
                                                                    </td>
                                                                    <td>&nbsp;</td>
                                                                    <td>&nbsp;</td>

                                                                </tr>
                                                            </c:if>

                                                            <c:if test="${isConsultant}">
                                                                <tr>
                                                                    <td>
                                                                        <label><b><%=CashBoxType.BRANCH%> Cashbox
                                                                            Opening Balance:</b></label>
                                                                    </td>
                                                                    <td align="left"><label><fmt:formatNumber
                                                                            value="${cashBoxOpeningBalance}"
                                                                            type="currency"
                                                                            currencySymbol="K"/></label>
                                                                    </td>
                                                                    <td>&nbsp;</td>
                                                                    <td>&nbsp;</td>
                                                                </tr>
                                                                <tr>
                                                                    <td>
                                                                        <label><b><%=CashBoxType.BRANCH%> Cashbox
                                                                            Available cash:</b> </label>
                                                                        <input type="hidden" id="locationCash" value="<fmt:formatNumber
                                                    value="${inBranchCashBoxBalance}"
                                                    type="currency"
                                                      currencySymbol=""/>"/>
                                                                    </td>
                                                                    <td align="left"><label
                                                                            id="availableCash"><fmt:formatNumber
                                                                            type="currency"
                                                                            currencySymbol="K"
                                                                            value="${inBranchCashBoxBalance}"/></label>
                                                                    </td>
                                                                    <td>&nbsp;</td>
                                                                    <td>&nbsp;</td>
                                                                </tr>

                                                            </c:if>

                                                            <c:if test="${(managesVault && !isConsultant) || module==offlineModuleName}">
                                                                <tr>
                                                                    <td>
                                                                        <label><b>Vault Available cash:</b> </label>
                                                                        <input type="hidden" id="locationCash" value="<fmt:formatNumber
                                                    value="${availableCash}"
                                                    type="currency"
                                                    currencySymbol=""/>"/>
                                                                    </td>
                                                                    <td><label
                                                                            id="availableCash"><fmt:formatNumber
                                                                            value="${availableCash}"
                                                                            type="currency"
                                                                            currencySymbol="K"/></label>
                                                                    </td>
                                                                    <td>&nbsp;</td>
                                                                    <td>&nbsp;</td>
                                                                </tr>
                                                            </c:if>
                                                            <tr>
                                                                <td class="specialUnderLine" colspan="5">&nbsp;</td>
                                                            </tr>
                                                            <c:choose>
                                                                <c:when test="${branchIsClosed}">
                                                                    <tr id="locationClosedMessageRow">
                                                                        <td>&nbsp;Cash Box transfer funds in: <i>Location
                                                                            is
                                                                            closed. Cash transfers cannot take place
                                                                            today.</i>
                                                                        </td>
                                                                    </tr>
                                                                </c:when>
                                                                <c:otherwise>
                                                                    <c:choose>
                                                                        <c:when test="${isBranchOnline && module==offlineModuleName}">
                                                                            <tr id="onlineMessageRow">
                                                                                <td colspan="3">&nbsp;Cash Box transfer
                                                                                    funds in: <i>Location is
                                                                                        online. Cash injections can only
                                                                                        be performed by the Branch
                                                                                        Manager.</i>
                                                                                </td>
                                                                            </tr>
                                                                        </c:when>
                                                                        <c:otherwise>
                                                                            <c:choose>
                                                                                <c:when test="${!isBranchOnline && module!=offlineModuleName}">
                                                                                    <tr id="offlineMessageRow">
                                                                                        <td colspan="3">&nbsp;Cash Box
                                                                                            funds transfer. <i>Location
                                                                                                is
                                                                                                offline. Cash box cash
                                                                                                transfers can only be
                                                                                                performed by the
                                                                                                Hub.</i>
                                                                                        </td>
                                                                                    </tr>
                                                                                </c:when>

                                                                                <c:otherwise>
                                                                                    <%--Branch is inUse, cash movements can be done--%>
                                                                                    <c:choose>
                                                                                        <c:when test="${managesVault || module==offlineModuleName}">
                                                                                            <c:choose>
                                                                                                <c:when test="${currentLocation.decentralized}">
                                                                                                    <c:if test="${!isConsultant}">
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
                                                                                                            ORDER BY firstName,lastName,username,cashBoxType;
                                                                                                            <sql:param
                                                                                                                    value="${locationId}"/>
                                                                                                        </sql:query>
                                                                                                    </c:if>

                                                                                                    <c:if test="${isConsultant}">
                                                                                                        <%--user is lead consultant, list available consultants except himself--%>
                                                                                                        <sql:query
                                                                                                                var="locationConsultantData">
                                                                                                            SELECT tbx.availableCash,tbx.cashBoxType, u.* FROM transfers_cash_box tbx,users u
                                                                                                            WHERE u.userId = tbx.consultantId AND u.locationId = tbx.locationId
                                                                                                            AND u.active = true
                                                                                                            AND u.latest = true
                                                                                                            AND tbx.latest = true
                                                                                                            AND tbx.active = true
                                                                                                            AND tbx.locationId = ?
                                                                                                            AND tbx.consultantId <> ?
                                                                                                            ORDER BY firstName,lastName,username,cashBoxType;
                                                                                                            <sql:param
                                                                                                                    value="${locationId}"/>
                                                                                                            <sql:param
                                                                                                                    value="${currentUser.userId}"/>
                                                                                                        </sql:query>
                                                                                                    </c:if>
                                                                                                    <tr id="consultantCashBoxesRow">
                                                                                                        <td style="vertical-align: top;">
                                                                                                            <strong>Consultant
                                                                                                                Cashboxes:</strong>
                                                                                                        </td>
                                                                                                        <td style="vertical-align: top;"
                                                                                                            colspan="4">
                                                                                                            <div style="overflow:auto;min-width:100px;width:100%;">
                                                                                                                <table cellspacing="5">
                                                                                                                    <c:forEach
                                                                                                                            items="${locationConsultantData.rows}"
                                                                                                                            var="consultant">
                                                                                                                        <tr>
                                                                                                                            <td>
                                                                                                                                    ${consultant.firstName} ${consultant.lastName}
                                                                                                                            </td>
                                                                                                                            <td align="right">
                                                                                                                                &nbsp;<a
                                                                                                                                    style="cursor: hand;"
                                                                                                                                    title="Click here to allocate funds to ${consultant.firstName} ${consultant.lastName}'s ${consultant.cashBoxType} cash box."
                                                                                                                                    onclick="showFundAllocationForm('${consultant.firstName} ${consultant.lastName}','${consultant.userId}','${consultant.cashBoxType}');
                                                                                                                                            showReceiptBookForm('${consultant.userId}','${consultant.firstName} ${consultant.lastName}');">${consultant.cashBoxType}</a>
                                                                                                                            </td>
                                                                                                                            <td>
                                                                                                                                &nbsp;
                                                                                                                            </td>
                                                                                                                            <td>
                                                                                                                                <label
                                                                                                                                        id="label${consultant.userId}"><fmt:formatNumber
                                                                                                                                        value="${consultant.availableCash}"
                                                                                                                                        type="currency"
                                                                                                                                        currencySymbol="K"/> </label>
                                                                                                                            </td>
                                                                                                                        </tr>
                                                                                                                    </c:forEach>
                                                                                                                </table>
                                                                                                            </div>
                                                                                                        </td>
                                                                                                    </tr>
                                                                                                    <tr>
                                                                                                        <td class="specialUnderLine"
                                                                                                            colspan="5">
                                                                                                            &nbsp;
                                                                                                        </td>
                                                                                                    </tr>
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
                                                                                                        ORDER BY firstName,lastName,username,cashBoxType;
                                                                                                        <sql:param
                                                                                                                value="${currentUser.locationId}"/>
                                                                                                    </sql:query>

                                                                                                    <tr id="disabledConsultantCashBoxesRow">
                                                                                                        <td>&nbsp;</td>
                                                                                                        <td colspan="4">
                                                                                                            <div style="overflow:auto; height:250px;min-width:100px;width:100%;">
                                                                                                                <table cellspacing="5">
                                                                                                                    <c:forEach
                                                                                                                            items="${locationConsultantData.rows}"
                                                                                                                            var="consultant">
                                                                                                                        <tr>
                                                                                                                            <td align="right">
                                                                                                                                &nbsp;
                                                                                                                                <label title="Location not under decentralized cash management">${consultant.firstName} ${consultant.lastName}</label>
                                                                                                                            </td>
                                                                                                                            <td>${consultant.cashBoxType}</td>
                                                                                                                            <td>
                                                                                                                                &nbsp;
                                                                                                                            </td>
                                                                                                                            <td>
                                                                                                                                <label
                                                                                                                                        id="label${consultant.userId}"><fmt:formatNumber
                                                                                                                                        value="${consultant.availableCash}"
                                                                                                                                        type="currency"
                                                                                                                                        currencySymbol="K"/> </label>
                                                                                                                            </td>
                                                                                                                        </tr>
                                                                                                                    </c:forEach>
                                                                                                                </table>
                                                                                                            </div>
                                                                                                        </td>
                                                                                                    </tr>
                                                                                                </c:otherwise>
                                                                                            </c:choose>
                                                                                        </c:when>
                                                                                        <c:otherwise>
                                                                                            <c:choose>
                                                                                                <c:when test="${isConsultant}">
                                                                                                    <c:choose>
                                                                                                        <c:when test="${currentLocation.decentralized}">
                                                                                                            <tr>
                                                                                                                <td>
                                                                                                                    &nbsp;
                                                                                                                </td>
                                                                                                                <td width=250px
                                                                                                                    align="right">
                                                                                                                    &nbsp;<a
                                                                                                                        style="cursor: hand;"
                                                                                                                        onclick="showTransferInForm();"
                                                                                                                        title="Click here to transfer funds back to the Branch vault."><c:out
                                                                                                                        value="Location Vault"/></a>
                                                                                                                </td>
                                                                                                                <td>
                                                                                                                </td>
                                                                                                            </tr>
                                                                                                        </c:when>
                                                                                                    </c:choose>
                                                                                                </c:when>
                                                                                                <c:otherwise>
                                                                                                    <tr>
                                                                                                        <td>&nbsp;Cash
                                                                                                            Box funds
                                                                                                            transfer:
                                                                                                            <i>${currentUser.firstName } ${currentUser.lastName}
                                                                                                                is not
                                                                                                                allowed
                                                                                                                to
                                                                                                                perform
                                                                                                                this
                                                                                                                task</i>
                                                                                                        </td>

                                                                                                    </tr>
                                                                                                </c:otherwise>
                                                                                            </c:choose>

                                                                                        </c:otherwise>
                                                                                    </c:choose>
                                                                                </c:otherwise>
                                                                            </c:choose>
                                                                        </c:otherwise>
                                                                    </c:choose>
                                                                </c:otherwise>
                                                            </c:choose>

                                                            <c:if test="${(managesVault && !isConsultant) || module ==offlineModuleName}">
                                                                <tr>
                                                                    <td class="specialUnderLine" colspan="5"></td>
                                                                </tr>
                                                                <tr>
                                                                    <td>
                                                                        <label><b>Branch Total cash:</b></label>
                                                                        <input type="hidden" id="locationTotalCash"
                                                                               value="<fmt:formatNumber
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
                                                        <%--End the listing of cash boxes--%>
                                                </td>
                                                <td class="specialTD" id="sep" style="display:none;" align="right"
                                                    width="1px">&nbsp;
                                                </td>
                                                <!-- Adjustment Form -->
                                                <td width="30%" valign="top">

                                                    <c:if test="${managesVault || module==offlineModuleName}">
                                                        <fieldset id="fundAllocationForm"
                                                                  style="vertical-align:top;width:100%;height:auto;margin-left:8pt;display:none">
                                                            <legend><label id="consultantName"></label></legend>
                                                            <div style="overflow:auto;min-height:200px;height:250px;vertical-align:top;">
                                                                <table width="100%"
                                                                       style="vertical-align:top;height:50px;"
                                                                       cellpadding="2" cellspacing="2">
                                                                    <tr>
                                                                        <td style="width:30%;" align="left">
                                                                            <label for="cashboxBalance">
                                                                                <strong>Available Cash:</strong></label>
                                                                        </td>
                                                                        <td style="width:70%;" align="left">
                                                                            <label id="cashboxBalance"
                                                                                   name="cashboxBalance">
                                                                                <font size="1"
                                                                                      face="Tahoma"><b></b></font></label>
                                                                            <input type="hidden" id="cashBoxAmt"
                                                                                   name="cashBoxAmt"/>
                                                                            <input type="hidden" id="consultantId"
                                                                                   name="consultantId"/>
                                                                        </td>
                                                                    </tr>
                                                                    <tr style="height:2px; vertical-align: top;">
                                                                        <td width="100px" align="right" colspan="2"
                                                                            class="specialUnderLine">&nbsp; &nbsp;
                                                                        </td>
                                                                    </tr>
                                                                    <tr>
                                                                        <td style="height:100%" colspan="2" width="100%"
                                                                            align="left">
                                                                            <label><strong>Pending Injections:</strong></label>
                                                                        </td>
                                                                    </tr>
                                                                    <tr>
                                                                        <td valign="bottom" colspan="2" width="100%"
                                                                            align="left">
                                                                            <div style="overflow:auto; min-width:300px;width:100%;">
                                                                                    <%--Shows a list of proposed cash injections, loaded dynamically--%>
                                                                                <table style="width: 100%;"
                                                                                       cellspacing="4"
                                                                                       id="proposedInjections">
                                                                                </table>
                                                                            </div>
                                                                        </td>
                                                                    </tr>
                                                                    <tr style="height:2px; width: 100%;">
                                                                        <td width="100px" align="right" colspan="2"
                                                                            class="specialUnderLine">&nbsp; &nbsp;
                                                                        </td>
                                                                    </tr>
                                                                    <tr style="height:15px;">
                                                                        <td colspan="2">
                                                                            <table>

                                                                                <c:if test="${managesVault && isConsultant}">
                                                                                    <tr>
                                                                                        <td>
                                                                                            <label for="cashSource"><font
                                                                                                    size="1"
                                                                                                    face="Tahoma"><b>Source:&nbsp;&nbsp;</b><em><font
                                                                                                    color="red">*</font></em></font></label>
                                                                                        </td>
                                                                                        <td>
                                                                                            <select id="cashSource"
                                                                                                    onchange="onSourceSelected();">
                                                                                                <option value="Cashbox">
                                                                                                    CashBox
                                                                                                </option>
                                                                                                <option value="Vault">
                                                                                                    Vault
                                                                                                </option>
                                                                                            </select>

                                                                                        </td>
                                                                                    </tr>
                                                                                    <tr>
                                                                                        <td>
                                                                                            <label for="cashDestinationDisplay"><font
                                                                                                    size="1"
                                                                                                    face="Tahoma"><b>Type:&nbsp;&nbsp;</b><em><font
                                                                                                    color="red">*</font></em></font></label>
                                                                                        </td>
                                                                                        <td>
                                                                                            <div id="cashDestinationDisplay"></div>
                                                                                        </td>
                                                                                    </tr>
                                                                                </c:if>


                                                                                <c:if test="${(managesVault && !isConsultant) && module != offlineModuleName}">
                                                                                    <tr>
                                                                                        <td>
                                                                                            <label for="cashSource"><font
                                                                                                    size="1"
                                                                                                    face="Tahoma"><b>Source:&nbsp;&nbsp;</b><em><font
                                                                                                    color="red">*</font></em></font></label>
                                                                                        </td>
                                                                                        <td>
                                                                                            <select id="cashSource"
                                                                                                    disabled="true">
                                                                                                <option value="Vault">
                                                                                                    Vault
                                                                                                </option>
                                                                                            </select>

                                                                                        </td>
                                                                                    </tr>
                                                                                    <tr>
                                                                                        <td>
                                                                                            <label for="cashDestinationDisplay"><font
                                                                                                    size="1"
                                                                                                    face="Tahoma"><b>Type:&nbsp;&nbsp;</b><em><font
                                                                                                    color="red">*</font></em></font></label>
                                                                                        </td>
                                                                                        <td>
                                                                                            <div id="cashDestinationDisplay"></div>
                                                                                        </td>
                                                                                    </tr>
                                                                                </c:if>

                                                                                <tr id="input">
                                                                                    <td align="right">
                                                                                        <label for="injectionAmount"><font
                                                                                                size="1"
                                                                                                face="Tahoma"><b>Amount:&nbsp;&nbsp;</b><em><font
                                                                                                color="red">*</font></em></font></label>
                                                                                    </td>
                                                                                    <td colspan="2">
                                                                                        <input tabindex="1" type="text"
                                                                                               class="textfield_effect"
                                                                                               id="injectionAmount"
                                                                                               name="injectionAmount"
                                                                                               onfocus="highlight(event);"
                                                                                               onblur="highlight(event);this.value = formatCurrency(this.value);"
                                                                                               size="30" value="0.00"
                                                                                               onclick="this.value='';"
                                                                                               maxlength="50"
                                                                                               style="width:100px"/>

                                                                                    </td>
                                                                                    <td align="left"><label>&#060;
                                                                                        &nbsp;</label>
                                                                                        <c:if test="${managesVault && isConsultant}">
                                                                                            <label
                                                                                                    id="vaultBalance"><font
                                                                                                    size="1"
                                                                                                    face="Tahoma"><b><fmt:formatNumber
                                                                                                    value="${inBranchCashBoxBalance}"/> </b></font></label>
                                                                                        </c:if>
                                                                                        <c:if test="${(managesVault && !isConsultant) || module==offlineModuleName}">
                                                                                            <label
                                                                                                    id="vaultBalance"><font
                                                                                                    size="1"
                                                                                                    face="Tahoma"><b><fmt:formatNumber
                                                                                                    type="currency"
                                                                                                    currencySymbol="K"
                                                                                                    value="${availableCash}"/> </b></font></label>
                                                                                        </c:if>

                                                                                    </td>
                                                                                </tr>

                                                                                <tr id="commands">
                                                                                    <td>&nbsp;</td>

                                                                                    <td align="center">

                                                                                        <c:choose>
                                                                                            <c:when test="${module == offlineModuleName}">
                                                                                                <input type="submit"
                                                                                                       id="btnInjectCash"
                                                                                                       name="btnInjectCash"
                                                                                                       value="Inject"
                                                                                                       style="width:75px"
                                                                                                       onclick="processCashInjection('btnInjectCash');"/>
                                                                                            </c:when>
                                                                                            <c:otherwise>
                                                                                                <input type="submit"
                                                                                                       id="btnInjectCash"
                                                                                                       name="btnInjectCash"
                                                                                                       value="Submit"
                                                                                                       style="width:75px"
                                                                                                       onclick="processForm('btnInjectCash');"/>
                                                                                            </c:otherwise>
                                                                                        </c:choose>


                                                                                        <input type="submit"
                                                                                               id="btnCancel"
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

                                                    <c:if test="${isConsultant && !managesVault}">
                                                        <fieldset id="transferInForm"
                                                                  style="vertical-align:top;width:75%;height:auto;margin-left:8pt;display:none">
                                                            <legend><label id="vaultName"><a
                                                                    onclick="hideForm('transferInForm');"
                                                                    title="Click here to hide form"
                                                                    style="cursor:hand">Location Vault (ZMW)</a></label>
                                                            </legend>
                                                            <table width="100%">
                                                                <tr style="height:20px">
                                                                    <td>
                                                                        <input type="hidden" id="consultantId"
                                                                               name="consultantId"/>
                                                                        <table style="vertical-align:top;">
                                                                            <tr>
                                                                                <td width="100px" align="right">
                                                                                    <label for="cashboxBalance">
                                                                                        <font size="1" face="Tahoma">
                                                                                            <b>Available
                                                                                                Cash: </b></font></label>
                                                                                </td>
                                                                                <td width="100px" align="left">
                                                                                    <label id="cashboxBalance"><font
                                                                                            size="1"
                                                                                            face="Tahoma"><b></b></font></label>

                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </td>
                                                                </tr>
                                                                <tr style="height:2px">
                                                                    <td>
                                                                        <table width="100%">
                                                                            <tr>
                                                                                <td class="specialUnderLine">&nbsp;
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
                                                                <tr>
                                                                    <td>
                                                                            <%--Shows a list of proposed cash injections--%>
                                                                        <div style="overflow:auto;min-height:50px;height:150px;width:410px;vertical-align:top;">
                                                                            <table cellspacing="4"
                                                                                   id="proposedTransferIn" width="390">

                                                                            </table>
                                                                        </div>
                                                                    </td>
                                                                </tr>
                                                                <tr style="height:40px;">
                                                                    <td>
                                                                        <table>

                                                                            <tr>
                                                                                <td>
                                                                                    <label for="cashSource"><font
                                                                                            size="1"
                                                                                            face="Tahoma"><b>Source:&nbsp;&nbsp;</b><em><font
                                                                                            color="red">*</font></em></font></label>
                                                                                </td>
                                                                                <td>
                                                                                    <select id="cashSource"
                                                                                            disabled="true">
                                                                                        <option value="cashbox">
                                                                                            Cashbox
                                                                                        </option>
                                                                                    </select>
                                                                                </td>
                                                                            </tr>
                                                                            <tr>
                                                                                <td>
                                                                                    <label for="cashDestinationDisplay"><font
                                                                                            size="1"
                                                                                            face="Tahoma"><b>Type:&nbsp;&nbsp;</b><em><font
                                                                                            color="red">*</font></em></font></label>
                                                                                </td>
                                                                                <td>
                                                                                    <div id="cashDestinationDisplay"></div>
                                                                                </td>
                                                                            </tr>

                                                                            <tr id="input">
                                                                                <td align="right">
                                                                                    <label for="transferOutAmt"><font
                                                                                            size="1"
                                                                                            face="Tahoma"><b>Amount:&nbsp;&nbsp;</b><em><font
                                                                                            color="red">*</font></em></font></label>
                                                                                </td>
                                                                                <td colspan="2">
                                                                                    <input tabindex="1" type="text"
                                                                                           class="textfield_effect"
                                                                                           id="transferOutAmt"
                                                                                           name="transferOutAmt"
                                                                                           onfocus="highlight(event);"
                                                                                           onblur="highlight(event);this.value = formatCurrency(this.value);"
                                                                                           onkeypress="return ensureNumeric(this);"
                                                                                           size="30" value="0.00"
                                                                                           onclick="this.value='';"
                                                                                           maxlength="50"
                                                                                           style="width:180px"/>

                                                                                </td>
                                                                                <td align="left"><label>&#060;
                                                                                    &nbsp;</label><label
                                                                                        id="availableBalance"><font
                                                                                        size="1"
                                                                                        face="Tahoma"><b><fmt:formatNumber
                                                                                        type="currency"
                                                                                        currencySymbol="K"
                                                                                        value="${availableCash}"/> </b></font></label>
                                                                                </td>
                                                                            </tr>
                                                                            <tr id="commands">
                                                                                <td>&nbsp;</td>
                                                                                <td align="center"><input type="submit"
                                                                                                          id="btnInjectCash"
                                                                                                          name="btnInjectCash"
                                                                                                          value="Submit"
                                                                                                          style="width:75px"
                                                                                                          onclick="processForm('btnInjectCash');"/>
                                                                                    <input type="submit" id="btnCancel"
                                                                                           name="btnCancel"
                                                                                           value="Close"
                                                                                           style="width:75px"
                                                                                           onclick="hideForm('transferInForm');"/>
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
                                                        </fieldset>
                                                    </c:if>

                                                </td>

                                                <td class="specialTD" id="sep1" style="display:none;" align="right"
                                                    width="5px">&nbsp;
                                                </td>

                                                <td width="30%" valign="top" height="100%">
                                                    <c:if test="${managesVault || module==offlineModuleName}">
                                                        <fieldset id="receiptBookManagementForm"
                                                                  style="vertical-align:top;width:100%;height:auto;margin-left:8pt;display:none">
                                                            <legend><label id="agentAssignedBookHeader"> Receipt Book
                                                                Management</label></legend>
                                                            <input type="hidden" id="agentId" name="agentId" value="">
                                                            <table width="100%">
                                                                <tr>
                                                                        <%--Assigned Books--%>
                                                                    <td>
                                                                        <div style="overflow:auto; min-height:220px;height:auto;vertical-align:top;">
                                                                            <table width="100%">
                                                                                <tr>
                                                                                        <%--Assigned books--%>
                                                                                    <td>
                                                                                        <table width="100%">
                                                                                            <tr>
                                                                                                <td>
                                                                                                    <div style="overflow:auto; height:170px;min-width:300px;width:100%;">
                                                                                                            <%--List of assigned books--%>
                                                                                                        <table cellspacing="10"
                                                                                                               id="bookAssignments">

                                                                                                        </table>
                                                                                                    </div>
                                                                                                </td>

                                                                                            </tr>
                                                                                        </table>
                                                                                    </td>
                                                                                </tr>

                                                                            </table>
                                                                        </div>
                                                                    </td>
                                                                </tr>
                                                                <tr>
                                                                        <%--Assignments--%>
                                                                    <td>
                                                                        <fieldset id="receiptBookAssignmentFieldSet"
                                                                                  style="vertical-align:top;width:100%;min-width:400px;min-height:200px;height:auto;margin-left:8pt;display:block">
                                                                            <legend id="agentBookAssignmentHeader">
                                                                                Assign New Book
                                                                            </legend>

                                                                            <div style="min-width:450px;min-height:300px;height:auto;vertical-align:top;">
                                                                                <table width="100%">

                                                                                    <tr id="warningFrame"
                                                                                        style="display:none;">
                                                                                        <td colspan="7"><label
                                                                                                id="warningBoard"
                                                                                                class="blinkytext"></label>
                                                                                        </td>
                                                                                    </tr>
                                                                                    <tr>
                                                                                        <td><label for="availableBooks"><font
                                                                                                size="1"
                                                                                                face="Tahoma"><b>Serial
                                                                                            Number:&nbsp;&nbsp;</b><em><font
                                                                                                color="red">*</font></em></font></label>
                                                                                        </td>
                                                                                        <td><select id="availableBooks"
                                                                                                    name="availableBooks"
                                                                                                    onchange="displayBookInfo();"
                                                                                                    tabindex="0">
                                                                                            <option value="0">Select
                                                                                                Book
                                                                                            </option>
                                                                                        </select></td>
                                                                                        <td><input type="hidden"
                                                                                                   id="serialNumber"
                                                                                                   name="serialNumber">
                                                                                        </td>
                                                                                        </td>
                                                                                        <td>&nbsp;</td>
                                                                                        <td>&nbsp;</td>
                                                                                        <td>&nbsp;</td>
                                                                                        <td>&nbsp;</td>
                                                                                    </tr>

                                                                                    <tr id="bookMetaInfo"
                                                                                        style="display:none">
                                                                                        <td colspan="7">
                                                                                            <table>
                                                                                                <tr>
                                                                                                    <td style="display:none;">
                                                                                                        <label for="bookSerialNumber"><font
                                                                                                                size="1"
                                                                                                                face="Tahoma"><b>Serial
                                                                                                            Number:&nbsp;&nbsp;</b></font></label>
                                                                                                    </td>
                                                                                                    <td style="display:none;">
                                                                                                        <label id="bookSerialNumber"><font
                                                                                                                size="1"
                                                                                                                face="Tahoma"><b>
                                                                                                            &nbsp;&nbsp;</b></font></label>
                                                                                                    </td>
                                                                                                </tr>
                                                                                                <tr>
                                                                                                    <td valign="middle">
                                                                                                        <label for="bookStartPage"><font
                                                                                                                size="1"
                                                                                                                face="Tahoma"><b>Start
                                                                                                            Page</b></font></label>
                                                                                                    </td>
                                                                                                    <td valign="middle"
                                                                                                        align="left">
                                                                                                        <label id="bookStartPage"
                                                                                                               style="text-align:center;"><font
                                                                                                                size="1"
                                                                                                                face="Tahoma"><b>
                                                                                                            &nbsp;&nbsp;</b></font></label>
                                                                                                    </td>
                                                                                                </tr>
                                                                                                <tr>
                                                                                                    <td valign="middle">
                                                                                                        <label for="bookEndPage"><font
                                                                                                                size="1"
                                                                                                                face="Tahoma"><b>End
                                                                                                            Page</b></font></label>
                                                                                                    </td>
                                                                                                    <td valign="middle"
                                                                                                        align="left">
                                                                                                        <label id="bookEndPage"><font
                                                                                                                size="1"
                                                                                                                face="Tahoma"><b>
                                                                                                            &nbsp;&nbsp;</b></font></label>
                                                                                                    </td>
                                                                                                </tr>
                                                                                                <tr>
                                                                                                    <td valign="middle">
                                                                                                        <label for="issued"><font
                                                                                                                size="1"
                                                                                                                face="Tahoma"><b>Issued</b></font></label>
                                                                                                    </td>
                                                                                                    <td valign="middle"
                                                                                                        align="left">
                                                                                                        <label
                                                                                                                id="issuedReceiptCount"><font
                                                                                                                size="1"
                                                                                                                face="Tahoma"><b>
                                                                                                            &nbsp;&nbsp;</b></font></label>
                                                                                                    </td>
                                                                                                </tr>
                                                                                                <tr>
                                                                                                    <td valign="middle">
                                                                                                        <label for="available"><font
                                                                                                                size="1"
                                                                                                                face="Tahoma"><b>Available </b></font></label>
                                                                                                    </td>
                                                                                                    <td valign="middle"
                                                                                                        align="left">
                                                                                                        <label
                                                                                                                id="availableReceiptCount"><font
                                                                                                                size="1"
                                                                                                                face="Tahoma"><b>
                                                                                                            &nbsp;&nbsp;</b></font></label>
                                                                                                    </td>
                                                                                                </tr>
                                                                                                <tr>
                                                                                                    <td valign="middle">
                                                                                                        <label id="viewAvailableReceipts">&nbsp;<a
                                                                                                                style="cursor:hand;"
                                                                                                                onclick="viewAvailableReceipts();"
                                                                                                                title="Click here to view receipts in this book.">View
                                                                                                            Book</a></label>
                                                                                                    </td>
                                                                                                    <td>&nbsp;</td>
                                                                                                </tr>
                                                                                            </table>
                                                                                        </td>

                                                                                    </tr>
                                                                                    <tr id="assignmentCommands"
                                                                                        style="display:none;">

                                                                                        <td align="center"><input
                                                                                                type="submit"
                                                                                                id="btnAssign"
                                                                                                name="btnAssign"
                                                                                                value="Issue"
                                                                                                style="width:75px"
                                                                                                onclick="assignReceiptBook();"/>

                                                                                        </td>
                                                                                        <td>&nbsp;</td>
                                                                                        <td colspan="6"><label
                                                                                                id="assignmentResponse"></label>
                                                                                        </td>
                                                                                    </tr>
                                                                                </table>
                                                                            </div>
                                                                        </fieldset>
                                                                    </td>
                                                                </tr>
                                                            </table>

                                                        </fieldset>
                                                    </c:if>
                                                </td>

                                            </tr>
                                        </table>
                                    </div>
                                    <br/>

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

