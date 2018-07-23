<%@ page import="com.mps.transfers.domain.business.interfaces.FundsControllerInterface" %>
<%@ page import="com.mps.transfers.domain.model.enums.CashBoxType" %>
<%@ page import="com.mps.transfers.domain.model.persistence.DatabaseConnector" %>
<%@ page import="com.mps.transfers.security.web.views.User" %>
<%@ page import="com.mps.transfers.spring.SpringApplicationContext" %>
<%@ page import="org.hibernate.Session" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.sql.Statement" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: May 9, 2012
  Time: 9:26:59 AM
  To change this template use File | Settings | File Templates.
--%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="util" uri="mps-util" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<html>
<head>
    <title>Branch EOD Reconciliation</title>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/Alerts.js"/>"></script>
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/scripts.js"/>"></script>
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/NumberToWords.js"/>"></script>
    <script type="text/javascript" language="javascript"
            src="<c:url value="/javascript/gen_Validatorv31.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/submission.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/WindowTracking.js"/>"></script>
    <style type="text/css">
        BODY {
            border: 0;
            margin: 0;
            cursor: default;
        }

        .cashClassification {
            font-family: Tahoma;
            font-weight: bold;
        }

        .labelText {
            font-family: Tahoma;
            font-weight: bold;
            color: #666666;
        }

        .header {
            font-family: Tahoma;
            font-weight: bolder;
        }

        .actual {
            font-family: Tahoma;
            font-weight: bold;
        }

        DIV {
            font-family: Tahoma;
            font-weight: bold;
        }

        .warning {
            /*visibility:hidden;*/
            display: none;
            font-family: Tahoma;
            font-weight: bold; /*color:red;           */
        }

        HR {
            width: 100%; /*font-size:smaller;*/
            color: green;
            vertical-align: bottom;
        }

        .specialTD {
            border-bottom-color: green;
            border-bottom-style: dashed;
            border-bottom-width: 1px;

        }

        .specialBottomLine {
            border-bottom-color: #96c4ec;
            border-bottom-style: solid;
            border-bottom-width: 1px;
        }
    </style>
</head>

<%
    Session hbmSession = null;
    Connection connection = null;
    Statement statement = null;
    ResultSet resultSet = null;

    try {
        User validUser = (User) session.getAttribute(User.SessionAttributeName);
        SimpleDateFormat simpleDateFormat = new SimpleDateFormat("MMM d, yyyy");
        FundsControllerInterface fundsController = (FundsControllerInterface) SpringApplicationContext.getApplicationContext().getBean("fundsController");
        connection = DatabaseConnector.getConnection();

        double eodAmount = 0;

        pageContext.setAttribute("currentUser", validUser);


        String sqlCashBoxAmt = "SELECT SUM(availableCash) AS inBranchCashBoxTotal FROM transfers_cash_box " +
                "WHERE locationId = " + validUser.getLocationId() + " AND cashBoxType = '" + CashBoxType.BRANCH + "' AND latest = true AND active = true;";
        Double inBranchCashBoxTotal = Double.valueOf("0");

        statement = connection.createStatement();
        resultSet = statement.executeQuery(sqlCashBoxAmt);
        while (resultSet.next()) {
            inBranchCashBoxTotal = resultSet.getDouble("inBranchCashBoxTotal");
        }
        resultSet.close();

        sqlCashBoxAmt = "SELECT SUM(availableCash) AS mobileCashBoxTotal FROM transfers_cash_box " +
                "WHERE locationId = " + validUser.getLocationId() + " AND cashBoxType = '" + CashBoxType.MOBILE + "' AND latest = true AND active = true;";
        Double mobileCashBoxTotal = Double.valueOf("0");
        resultSet = statement.executeQuery(sqlCashBoxAmt);
        while (resultSet.next()) {
            mobileCashBoxTotal = resultSet.getDouble("mobileCashBoxTotal");
        }

        while (resultSet.next()) {
            inBranchCashBoxTotal = resultSet.getDouble("inBranchCashBoxTotal");
        }

        Double vaultBalance = fundsController.getFundsAtLocation(validUser.getLocationId());

        Double availableBalance = vaultBalance - (inBranchCashBoxTotal + mobileCashBoxTotal);
        pageContext.setAttribute("availableBalance", availableBalance);
        pageContext.setAttribute("inBranchCashBoxTotal", inBranchCashBoxTotal);
        pageContext.setAttribute("mobileCashBoxTotal", mobileCashBoxTotal);


        String availableCashQuery = "SELECT tv.availableCash AS 'AvailableCash',l.locationName FROM transfers_vault tv, locations l " +
                "WHERE l.locationId = tv.locationId AND tv.latest = true AND l.active = true AND DATE(tv.transactionTime) = DATE(NOW()) AND tv.locationId = " + validUser.getLocationId() + ";";

        statement = connection.createStatement();
        resultSet = statement.executeQuery(availableCashQuery);
        while (resultSet.next()) {
            double availableCash = resultSet.getDouble("AvailableCash");

            eodAmount = (eodAmount == 0) ? availableCash : eodAmount;

            pageContext.setAttribute("availableCash", availableCash);
            pageContext.setAttribute("eodTotal", eodAmount);
        }
    } catch (Exception ex) {
        ex.printStackTrace();
    } finally {

        try {
            if (resultSet != null) {
                resultSet.close();
            }
            if (statement != null) {
                statement.close();
            }
            if (connection != null) {
                connection.close();
            }


        } catch (SQLException sqe) {
            sqe.printStackTrace();
        }
    }

%>

<script type="text/javascript">

    var alertpath = '<c:url value="/Dialogs/SystemDialog.jsp"/>';
    var invokedFor = "";
    var forCashBoxType = "";
    var r_invokedBy = "";
    var reconciledReceiptsCount = 0, exceptionReceiptsCount = 0, voidedReceiptsCount = 0, confirmedReceiptsCount = 0,
        unclassifiedReceiptsCount = 0;

    function hideForm() {
        document.getElementById("inBranchCashBoxDrillDown").style.display = "none";
        document.getElementById("transferReceiptReconciliation").style.display = "none";
    }

    function showCashBoxDrillDown(consultantName, consultantId, cashBoxType) {
        var container = document.getElementById("inBranchCashBoxDrillDown");
        var displayMode = container.style.display;
//    if (invokedFor != consultantId || forCashBoxType != cashBoxType) {
        container.style.display = "block";
        document.getElementById("drillDownTitle").innerHTML = "<b>" + consultantName + "</b>'s " + cashBoxType + " Cashbox (ZMW)";
        var url = "<c:url value="actionCashboxDrillDown.jsp"/>?cashBoxType=" + cashBoxType + "&consultantId=" + consultantId + "&locationId=${currentUser.locationId}";
        quickServerCall(url);
//    }

        invokedFor = consultantId;
        forCashBoxType = cashBoxType;

    }


    function quickServerCall(url) {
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

                    document.getElementById("startingBalance").innerHTML = "<font face=\"Tahoma\">" + ((startingBalance != 0) ? formatCurrency(startingBalance) : "0.00") + "</font>";
                    document.getElementById("cashInjection").innerHTML = "<font face=\"Tahoma\">" + ((cashInjection != 0) ? formatCurrency(cashInjection) : "0.00") + "</font>";
                    document.getElementById("cashIn").innerHTML = "<font face=\"Tahoma\">" + ((cashIn != 0) ? formatCurrency(cashIn) : "0.00") + "</font>";
                    document.getElementById("cashOut").innerHTML = "<font face=\"Tahoma\">" + ((cashOut != 0) ? formatCurrency(cashOut) : "0.00") + "</font>";
                    document.getElementById("cashReceipt").innerHTML = "<font face=\"Tahoma\">" + ((cashReceipt != 0) ? formatCurrency(cashReceipt) : "0.00") + "</font>";
                    document.getElementById("reversals").innerHTML = "<font face=\"Tahoma\">" + ((reversals != 0) ? formatCurrency(reversals) : "0.00") + "</font>";
                    document.getElementById("cancellations").innerHTML = "<font face=\"Tahoma\">" + ((cancellations != 0) ? formatCurrency(cancellations) : "0.00") + "</font>";
                    document.getElementById("cashOnHand").innerHTML = "<font face=\"Tahoma\"><b>" + ((cashOnHand != 0) ? formatCurrency(cashOnHand) : "0.00") + "</b></font>";
                }
            }
        };
        ajaxRequest.open("GET", url, true);
        ajaxRequest.send(null);
    }


    function loadAgentReconSummary(agentId) {
        var url = "<c:url value="actionLoadAgentReconSummary.jsp"/>?agentId=" + agentId;
        var ajaxRequest = GetBrowserXMLHttpRequest();
        // Create a function that will receive data sent from the server
        ajaxRequest.onreadystatechange = function () {
            if (ajaxRequest.readyState == 4) {
                var response = ajaxRequest.responseText;
                response = response.trimAll();

                var responseColumns = response.split("|");
                if (responseColumns.length > 4) {
                    reconciledReceiptsCount = responseColumns[0];
                    exceptionReceiptsCount = responseColumns[1];
                    unclassifiedReceiptsCount = responseColumns[2];
                    voidedReceiptsCount = responseColumns[3];
                    confirmedReceiptsCount = responseColumns[4];

                    document.getElementById("reconciledReceipts").innerHTML = ": &nbsp; " + reconciledReceiptsCount;
                    document.getElementById("exceptionReceipts").innerHTML = ": &nbsp; " + exceptionReceiptsCount;
                    document.getElementById("voidedReceipts").innerHTML = ": &nbsp; " + voidedReceiptsCount;
                    document.getElementById("confirmedReceipts").innerHTML = ": &nbsp; " + confirmedReceiptsCount;
                    document.getElementById("unclassifiedReceipts").innerHTML = ": &nbsp; " + unclassifiedReceiptsCount;
                } else {
                    document.getElementById("reconciledReceipts").innerHTML = ": &nbsp; 0";
                    document.getElementById("exceptionReceipts").innerHTML = ": &nbsp; 0";
                    document.getElementById("voidedReceipts").innerHTML = ": &nbsp; 0";
                    document.getElementById("confirmedReceipts").innerHTML = ": &nbsp; 0";
                    document.getElementById("unclassifiedReceipts").innerHTML = ": &nbsp; 0";
                }

            }
        };
        ajaxRequest.open("GET", url, true);
        ajaxRequest.send(null);
    }

    function loadTransferReceipts(agentName, agentId) {
        /*document.getElementById('btnPrintAgentReconciliation').style.display = 'none';*/
        var container = document.getElementById("transferReceiptReconciliation");
        if (container.style.display == "none" || r_invokedBy != agentId) {
            var url = "<c:url value="actionLoadTransferReceipts.jsp"/>?agentId=" + agentId;

            var ajaxRequest = GetBrowserXMLHttpRequest();


            deleteRequestRows('transferReceipts');
            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function () {
                if (ajaxRequest.readyState == 4) {
                    var response = ajaxRequest.responseText;
                    response = response.trimAll();

                    document.getElementById('agentId').value = agentId;
                    document.getElementById('transferReceiptReconciliation').style.display = 'block';
                    document.getElementById("btnSaveReconciliation").style.display = 'none';
                    //                document.getElementById("reconciliationCommands").style.display = 'none';
                    agentName = "<b>" + agentName + "</b>";
                    document.getElementById("reconSummaryHeader").innerHTML = agentName + "'s Reconciliation Summary";
                    document.getElementById("agentReceiptBooksHeader").innerHTML = agentName + "'s Receipts Reconciliation";

                    var table = document.getElementById('transferReceipts');
                    deleteRequestRows('transferReceipts');

                    var header = table.insertRow(0);

                    var hCell1 = header.insertCell(0);
                    hCell1.width = '16.67%';
                    hCell1.innerHTML = "<b>Book # </b>";
                    var hCell2 = header.insertCell(1);
                    hCell2.width = '16.67%';
                    hCell2.innerHTML = "<b>Receipt #</b>";
                    var hCell3 = header.insertCell(2);
                    hCell3.width = '16.67%';
                    hCell3.innerHTML = "<b>Transfer #</b>";
                    var hCell4 = header.insertCell(3);
                    hCell4.width = '16.67%';
                    hCell4.innerHTML = "<b>Trans. Type</b>";
                    var hCell5 = header.insertCell(4);
                    hCell5.width = '16.67%';
                    hCell5.innerHTML = "<b> Select Status </b>";
                    var hCell6 = header.insertCell(5);
                    hCell6.width = '16.67%';
                    hCell6.innerHTML = "<b> Selected Status </b>";

                    var rows = response.split('#');
                    if (rows != null && rows.length > 0) {

                        for (var i = 0; i < rows.length; i++) {
                            var dataRow = rows[i];
                            var columns = dataRow.split('|');
                            if (columns != null && columns.length > 1) {
                                var bookSerialNumber;
                                var pageSerialNumber;
                                var transferNumber;
                                var transactionType;

                                bookSerialNumber = columns[0];
                                pageSerialNumber = columns[1];
                                transferNumber = columns[2];
                                transactionType = columns[3];

                                //Add row to the table
                                var rowCount = table.rows.length;
                                var row = table.insertRow(rowCount);

                                var cell1 = row.insertCell(0);
                                cell1.id = bookSerialNumber;
                                var bookSerialNumberLabel = document.createElement("label");
                                bookSerialNumberLabel.innerHTML = bookSerialNumber;
                                cell1.appendChild(bookSerialNumberLabel);

                                var cell2 = row.insertCell(1);
                                var pageSerialNumberLabel = document.createElement("label");
                                pageSerialNumberLabel.innerHTML = pageSerialNumber;
                                cell2.appendChild(pageSerialNumberLabel);

                                var cell3 = row.insertCell(2);
                                var transferNumberLabel = document.createElement("label");
                                transferNumberLabel.innerHTML = transferNumber;
                                cell3.appendChild(transferNumberLabel);

                                var cell4 = row.insertCell(3);
                                var transactionTypeLabel = document.createElement("label");
                                transactionTypeLabel.innerHTML = transactionType;
                                cell4.appendChild(transactionTypeLabel);

                                var stateSelect = document.createElement("select");
                                stateSelect.setAttribute("id", 'slct_' + bookSerialNumber + '_' + pageSerialNumber);
                                stateSelect.setAttribute("name", 'slct_' + bookSerialNumber + '_' + pageSerialNumber);
                                stateSelect.style.width = "100px";
                                stateSelect.setAttribute("onchange", function () {
                                    drpOptionChange()
                                });


                                /*
                                 * setting an onchange event
                                 */
                                /*
                                 Create option elements
                                 */
                                var option;
                                option = document.createElement("option");
                                option.setAttribute("value", "Unclassified");
                                option.innerHTML = "Select State";
                                stateSelect.appendChild(option);

                                if (transferNumber != null && transferNumber.trimAll() != '') {
                                    option = document.createElement("option");
                                    option.setAttribute("value", "Reconciled");
                                    option.innerHTML = "Reconciled";
                                    stateSelect.appendChild(option);
                                }

                                option = document.createElement("option");
                                option.setAttribute("value", "Exception");
                                option.innerHTML = "Exception";
                                stateSelect.appendChild(option);

                                option = document.createElement("option");
                                option.setAttribute("value", "Voided");
                                option.innerHTML = "Voided";
                                stateSelect.appendChild(option);

                                var cell5 = row.insertCell(4);
                                cell5.appendChild(stateSelect);

                                var cell6 = row.insertCell(5);
                                cell6.setAttribute("id", 'lbl_' + bookSerialNumber + '_' + pageSerialNumber);
                                cell6.innerHTML = ' &nbsp; ';

                                if (i == 0) {
                                    document.getElementById("btnSaveReconciliation").style.display = 'block';
                                    //                                document.getElementById("reconciliationCommands").style.display = 'block';
                                    document.getElementById('btnSaveReconciliation').disabled = false;
                                }

                            }
                        }

                    }
                }
            };
            ajaxRequest.open("GET", url, true);
            ajaxRequest.send(null);
        }
        else {
            container.style.display = "none";
        }

        r_invokedBy = agentId;

    }

    function drpOptionChange() {

        var activeElement = document.activeElement;
        //parent sub_recon.jsp
        parent.receiptReconProgressBarOn();
        if (activeElement != null) {
            var id = activeElement.id;
            var idColumns = id.split('_');
            if (idColumns.length > 2) {
                var bookSerialNumber = idColumns[1];
                var pageSerialNumber = idColumns[2];

                var selectedOption = activeElement.value;

                var url = "<c:url value="actionClassifyTransferReceipt.jsp"/>?bookSerialNumber=" + bookSerialNumber + "&pageSerialNumber=" + pageSerialNumber + "&selectedOption=" + selectedOption;
                var ajaxRequest = GetBrowserXMLHttpRequest();
                // Create a function that will receive data sent from the server
                ajaxRequest.onreadystatechange = function () {
                    if (ajaxRequest.readyState == 4) {
                        var response = ajaxRequest.responseText;
                        response = response.trimAll();

                        var responseColumns = response.split("|");
                        if (responseColumns.length > 1) {
                            var code = responseColumns[0];
                            if (code == 0) {
                                document.getElementById('lbl_' + bookSerialNumber + '_' + pageSerialNumber).innerHTML = selectedOption;
                                if (selectedOption == 'Unclassified') {
                                    unclassifiedReceiptsCount++;
                                    document.getElementById("unclassifiedReceipts").innerHTML = ": &nbsp; " + unclassifiedReceiptsCount;
                                }
                                else if (selectedOption == 'Reconciled') {
                                    reconciledReceiptsCount++;
                                    unclassifiedReceiptsCount = unclassifiedReceiptsCount - 1;
                                    document.getElementById("reconciledReceipts").innerHTML = ": &nbsp; " + reconciledReceiptsCount;
                                    document.getElementById("unclassifiedReceipts").innerHTML = ": &nbsp; " + unclassifiedReceiptsCount;
                                } else if (selectedOption == 'Exception') {
                                    exceptionReceiptsCount++;
                                    unclassifiedReceiptsCount = unclassifiedReceiptsCount - 1;
                                    document.getElementById("exceptionReceipts").innerHTML = ": &nbsp; " + exceptionReceiptsCount;
                                    document.getElementById("unclassifiedReceipts").innerHTML = ": &nbsp; " + unclassifiedReceiptsCount;
                                } else if (selectedOption == 'Voided') {
                                    voidedReceiptsCount++;
                                    unclassifiedReceiptsCount = unclassifiedReceiptsCount - 1;
                                    document.getElementById("voidedReceipts").innerHTML = ": &nbsp; " + voidedReceiptsCount;
                                    document.getElementById("unclassifiedReceipts").innerHTML = ": &nbsp; " + unclassifiedReceiptsCount;
                                }

                                document.getElementById('btnSaveReconciliation').removeAttribute('disabled');

                            }

                        }

                        parent.receiptReconProgressBarOff();
                    }
                };
                ajaxRequest.open("GET", url, true);
                ajaxRequest.send(null);
            }

        }
    }

    function confirmAgentReconciliation() {
        var agentId = document.getElementById('agentId').value;
        document.getElementById('btnSaveReconciliation').disabled = true;
        document.getElementById('btnPrintAgentReconciliation').style.display = 'none';

        var url = "<c:url value="actionConfirmAgentTransferReceipts.jsp"/>?agentId=" + agentId;
        var ajaxRequest = GetBrowserXMLHttpRequest();

        // Create a function that will receive data sent from the server
        ajaxRequest.onreadystatechange = function () {
            if (ajaxRequest.readyState == 4) {
                var response = ajaxRequest.responseText;
                response = response.trimAll();

                var responseColumns = response.split('|');

                if (responseColumns.length > 1) {
                    var code = responseColumns[0];
                    var msg;
                    if (code == 0) {
                        var affectedRecords = responseColumns[1];
                        msg = responseColumns[2];

                        confirmedReceiptsCount = Number(confirmedReceiptsCount) + Number(affectedRecords);
                        document.getElementById("confirmedReceipts").innerHTML = ": &nbsp; " + confirmedReceiptsCount;
                        document.getElementById('btnPrintAgentReconciliation').style.display = 'block';
                        /*printAgentReconciliation();*/

                    }
                    else {
                        msg = responseColumns[1];
                        alertDlg(alertpath, 'dvuExclamation', msg, 350, 160, 'dvuOKOnly');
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
            }

        } catch (e) {
        }
    }

    function printAgentReconciliation() {
        var agentId = document.getElementById('agentId').value;
        var page = '<c:url value="agentReconciliationPrint.jsp"/>?agentId=' + agentId;

        launchWin(1000, 400, page, 1, window, true);

    }

</script>
<c:set var="dateFormat" value="HH:mm, dd MMM yyyy"/>
<body>
<div style="overflow:auto; height:490px;width:1500px;">
    <sql:setDataSource dataSource="jdbc/ads"/>

    <fieldset style="width:auto;margin-left:8pt;">
        <legend> Consultant EOD
        </legend>
        <c:set var="fractions" value="2"/>
        <table style="width:100%;">
            <tr>
                <td align="left" valign="top">

                    <fieldset style="width:100%;margin-left:8pt;">
                        <legend>Cash Boxes (ZMW)</legend>
                        <div style="overflow:auto; height:365px;min-width:400px;width:400px;">
                            <table cellspacing="10" width="100%">
                                <sql:query var="cashBoxData">
                                    SELECT u.firstName,u.lastName,u.username,tcbx.* FROM transfers_cash_box tcbx,users u
                                    WHERE u.userId = tcbx.consultantId AND u.locationId = tcbx.locationId
                                    AND u.locationId = ?
                                    AND u.latest = true AND u.active = true AND tcbx.latest = true AND tcbx.active = true ORDER BY
                                    u.firstName,u.lastName,u.userName,cashBoxType;
                                    <sql:param value="${currentUser.locationId}"/>
                                </sql:query>
                                <c:forEach items="${cashBoxData.rows}" var="cashBox">
                                    <tr>
                                        <td width="300px"><font
                                                face="Tahoma">&nbsp;${cashBox.firstName} ${cashBox.lastName}</font>
                                        </td>
                                        <td>
                                            <a style="cursor:hand;"
                                               onclick="showCashBoxDrillDown('${cashBox.firstName} ${cashBox.lastName}', '${cashBox.consultantId}','${cashBox.cashBoxType}');loadTransferReceipts('${cashBox.firstName} ${cashBox.lastName}','${cashBox.consultantId}');loadAgentReconSummary('${cashBox.consultantId}');"
                                               title="${cashBox.firstName} ${cashBox.lastName}'s ${cashBox.cashBoxType} Cashbox"><font
                                                    face="Tahoma">
                                                    ${cashBox.cashBoxType}</font></a></td>
                                        <td><label style="position:relative;"
                                                   id="label${cashBox.consultantId}"><font
                                                face="Tahoma"><fmt:formatNumber
                                                value="${cashBox.availableCash}"
                                                type="currency"
                                                currencySymbol="K"/></font></label>
                                        </td>
                                    </tr>

                                </c:forEach>
                                <tr>
                                    <td colspan="2" class="specialBottomLine">&nbsp;</td>
                                </tr>

                                <tr>
                                    <td align="right" width="200px">&nbsp;<label
                                            title="Total funds held in all in-branch cash boxes"><font face="Tahoma"><b>In-Branch
                                        Cash
                                        Boxes Total:&nbsp;</b></font></label>
                                    </td>
                                    <td align="right"><label style="position:relative; color: red;"><fmt:formatNumber
                                            value="${inBranchCashBoxTotal}"
                                            type="currency"
                                            currencySymbol="K"/></label>
                                    </td>
                                </tr>

                                <tr>
                                    <td align="right" width="200px">&nbsp;<label
                                            title="Total funds held in all mobile cash boxes"><font
                                            face="Tahoma"></font><b>Mobile Cash
                                        Boxes Total:&nbsp;</b></label>
                                    </td>
                                    <td align="right"><label style="position:relative; color:red;"><fmt:formatNumber
                                            value="${mobileCashBoxTotal}"
                                            type="currency"
                                            currencySymbol="K"/></label>
                                    </td>
                                </tr>
                                <tr>

                                    <td align="right" width="200px">&nbsp;<label
                                            title="Funds available in the branch vault"><font face="Tahoma"><b>Branch
                                        Vault Cash
                                        On-Hand:&nbsp;</b></font></label>

                                    </td>
                                    <td align="right"><label style="position:relative; color: green;"><fmt:formatNumber
                                            value="${availableBalance}"
                                            type="currency"
                                            currencySymbol="K"/></label>
                                    </td>
                                </tr>
                                <tr>
                                    <td colspan="2" class="specialBottomLine">&nbsp;</td>
                                </tr>
                                <tr>
                                    <td align="right" width="200px">&nbsp;<label
                                            title="Total branch cash, as sum of mobile, in-branch and vault cash."><font
                                            face="Tahoma"></font><b>Total Branch Cash:&nbsp;</b></label>
                                    </td>
                                    <td><label style="position:relative;"><b><fmt:formatNumber
                                            value="${eodTotal}"
                                            type="currency"
                                            currencySymbol="K"/></b></label>
                                    </td>
                                </tr>
                            </table>
                        </div>
                    </fieldset>
                </td>
                <td>&nbsp;</td>
                <td align="left" valign="top" style="display:none" id="inBranchCashBoxDrillDown">
                    <fieldset style="width:auto;margin-left:8pt;">
                        <legend><label id="drillDownTitle"></label></legend>
                        <table cellspacing="5" width="100%">
                            <tr>
                                <td width="150px"><label>Starting Balance:</label></td>
                                <td><label id="startingBalance"></label></td>
                            </tr>
                            <tr>
                                <td width="150px"><label>Cash Injection:</label></td>
                                <td><label id="cashInjection"></label></td>
                            </tr>
                            <tr>
                                <td width="150px"><label>Cash In:</label></td>
                                <td><label id="cashIn"></label></td>
                            </tr>
                            <tr>
                                <td width="150px"><label>Cash Out:</label></td>
                                <td><label id="cashOut"></label></td>
                            </tr>
                            <tr>
                                <td width="150px"><label>Cash Receipt:</label></td>
                                <td><label id="cashReceipt"></label></td>
                            </tr>
                            <tr>
                                <td width="150px"><label>Reversals:</label></td>
                                <td><label id="reversals"></label></td>
                            </tr>
                            <tr>
                                <td width="150px"><label>Cancellations:</label></td>
                                <td><label id="cancellations"></label></td>
                            </tr>
                            <tr>
                                <td colspan="2" class="specialBottomLine">&nbsp;</td>
                            </tr>
                            <tr>
                                <td width="150px"><label class="cashClassification">Cash On Hand:</label></td>
                                <td><label id="cashOnHand" class="cashClassification"></label></td>
                            </tr>
                        </table>
                    </fieldset>
                </td>
                <%--Transfer receipt Reconciliation--%>
                <td id="transferReceiptReconciliation" align="left" valign="top" style="display:none;">
                    <table>
                        <tr>
                            <td>
                                <fieldset id="receiptBookManagementForm"
                                          style="vertical-align:top;width:100%;height:auto;margin-left:8pt;">
                                    <legend><label id="agentReceiptBooksHeader">Transfer Receipt Reconciliation</label>
                                    </legend>

                                    <div style="overflow:auto; height:250px;min-width:300px;width:600px;">
                                        <table width="100%" id="transferReceipts">

                                        </table>
                                    </div>
                                </fieldset>
                            </td>
                        </tr>
                        <tr id="reconciliationCommands" style="display:block;">
                            <td>
                                <table width="100%" style="margin-left:9pt">
                                    <tr>
                                        <td width="19%">&nbsp; <input type="hidden" name="agentId" id="agentId"
                                                                      value=""></td>
                                        <td width="19%">&nbsp;</td>
                                        <td width="19%">&nbsp;</td>
                                        <td width="24%" align="center">
                                            <button type="input" name="btnSaveReconciliation"
                                                    id="btnSaveReconciliation"
                                                    style="height:30px;width:100px;"
                                                    title="Click here to save reconciliation"
                                                    onclick="confirmAgentReconciliation();">
                                                <table>
                                                    <tr>
                                                        <td valign="middle"><img
                                                                src="<c:url value="/images/icons/save.png"/>"
                                                                width="16"
                                                                height="16"></td>
                                                        <td valign="middle">Save</td>
                                                    </tr>
                                                </table>

                                            </button>
                                        </td>
                                        <td width="20%" align="center">
                                            <button type="submit" name="btnPrintAgentReconciliation"
                                                    id="btnPrintAgentReconciliation"
                                                    style="height:30px;width:100px;"
                                                    title="Click here to print confirmed reconciliation"
                                                    onclick="printAgentReconciliation()" style="display:block;">
                                                <table>
                                                    <tr>
                                                        <td valign="middle">
                                                            <img
                                                                    src="<c:url value="/images/icons/button_print.gif"/>"
                                                                    width="16"
                                                                    height="16">
                                                        </td>
                                                        <td valign="middle">Print</td>
                                                    </tr>
                                                </table>

                                            </button>
                                        </td>
                                    </tr>
                                </table>
                            </td>


                        </tr>
                        <tr>
                            <td>
                                <fieldset style="vertical-align:top;width:70%;height:105px;margin-left:8pt;">
                                    <legend><label id="reconSummaryHeader">Consultant's Reconciliation Summary</label>
                                    </legend>
                                    <div style="overflow:auto; height:105px;min-width:100px;width:200px;">
                                        <table width="100%" id="consultantSummary">
                                            <tr>
                                                <td width="90px" class="labelText">Reconciled</td>
                                                <%--<td width="5px"><label class="cashClassification">: &nbsp;</label></td>--%>
                                                <td id="reconciledReceipts" class="labelText" align="left">: &nbsp; 0
                                                </td>
                                            </tr>
                                            <tr>
                                                <td class="labelText">Exceptions</td>
                                                <%--<td><label class="cashClassification">: &nbsp;</label></td>--%>
                                                <td id="exceptionReceipts" class="labelText" align="left">: &nbsp; 0
                                                </td>
                                            </tr>
                                            <tr>
                                                <td class="labelText">Voided</td>
                                                <%--<td><label class="cashClassification">: &nbsp;</label></td>--%>
                                                <td id="voidedReceipts" class="labelText" align="left">: &nbsp; 0</td>
                                            </tr>
                                            <tr>
                                                <td class="labelText">Unclassified</td>
                                                <%--<td><label class="cashClassification">: &nbsp;</label></td>--%>
                                                <td id="unclassifiedReceipts" class="labelText" align="left">: &nbsp;
                                                    0
                                                </td>
                                            </tr>
                                            <tr>
                                                <td class="labelText">Confirmed</td>
                                                <%--<td><label class="cashClassification">: &nbsp;</label></td>--%>
                                                <td id="confirmedReceipts" class="labelText" align="left">: &nbsp; 0
                                                </td>
                                            </tr>
                                        </table>
                                    </div>
                                </fieldset>
                            </td>
                        </tr>
                    </table>
                </td>

            </tr>
        </table>
    </fieldset>
</div>
</body>
</html>