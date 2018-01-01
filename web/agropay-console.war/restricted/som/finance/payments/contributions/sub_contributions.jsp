<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Nov 28, 2012
  Time: 12:17:47 PM
  To change this template use File | Settings | File Templates.
 --%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="util" uri="mps-util" %>

<util:noCache/>
<html>
<head><title>Pending Payment</title>

    <link rel="stylesheet" type="text/css" href="<c:url value="/css/applicationStyle.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlx.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/layout/codebase/skins/dhtmlxlayout_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/windows/codebase/skins/dhtmlxwindows_dhx_skyblue.css"/>">

    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>

    <script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/submission.js"/>"></script>

    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.js"/>"></script>
    <script type="text/javascript">
        var dhxModuleLayout,dhxLayoutCenter;
        var dhxToolbar;
        var appSkin = 'dhx_skyblue';
        var searchValue = '';

        function setupLayout() {

            var width = screen.availWidth*0.6;
            dhxModuleLayout = new dhtmlXLayoutObject(document.body, "1C");
            dhxModuleLayout.cells("a").hideHeader();
            dhxToolbar = dhxModuleLayout.cells("a").attachToolbar();
            dhxToolbar.setSkin(appSkin);
            setupToolBar(dhxToolbar);
            dhxLayoutCenter = dhxModuleLayout.cells("a").attachLayout("2U");
            dhxLayoutCenter.cells("a").hideHeader();
            dhxLayoutCenter.cells("b").hideHeader();
            dhxLayoutCenter.cells("a").setWidth(width);
            setupFarmerContributionsGrid();
            setupZIAMISContributionsGrid();
            //loadNoContext();

        }

        function setupFarmerContributionsGrid() {
            dhxLayoutCenter.cells("a").setText("Contribution Collection Records");
            dhxLayoutCenter.cells("a").showHeader();
            loadFarmerContributionsGrid(searchValue);

        }

        function setupZIAMISContributionsGrid() {
            dhxLayoutCenter.cells("b").setText("ZIAMIS Response Records");
            dhxLayoutCenter.cells("b").showHeader();
            loadZIAMISResponsesGrid(searchValue);
        }

        function loadNoContext() {
            var contextUrl = '<c:url value="noContext.jsp?moduleIcon=calc.png"/> ';
            dhxLayoutCenter.cells("b").attachURL(contextUrl);
        }

        function setupToolBar(toolbar) {
            toolbar.setIconsPath("<c:url value="/images/icons/" />");
            toolbar.addButton('btnSearch', 1, "", "view.png", "view.png");
            toolbar.disableItem("btnSearch");
            toolbar.addInput("searchText", 2, "", 200);
            toolbar.setItemToolTip('btnSearch', 'Search for a work package');
            toolbar.setItemToolTip('searchText', 'Type in search value and hit enter');
            toolbar.addSeparator("sep1", 3);
            toolbar.addButton('btnRefresh', 4, "Refresh", "refresh.png", "refresh.png");
            toolbar.setItemToolTip('btnRefresh', 'Refresh the list');

            toolbar.attachEvent("onClick", onButtonClick);
            toolbar.attachEvent("onEnter", handleEnter);
        }

        function handleEnter(itemId) {
            if (itemId == 'searchText') {
                var searchValue = dhxToolbar.getValue(itemId);
                loadFarmerContributionsGrid(searchValue);
                loadZIAMISResponsesGrid(searchValue);
            }
        }

        function loadFarmerContributionsGrid(searchValue) {
            var gridUrl = "<c:url value="receivedATDGrid.jsp"/>?searchValue=" + searchValue;
            dhxLayoutCenter.cells("a").attachURL(gridUrl);
        }

        function loadZIAMISResponsesGrid(searchValue) {
            var gridUrl = "<c:url value="ziamisConfirmationsGrid.jsp"/>?searchValue=" + searchValue;
            dhxLayoutCenter.cells("b").attachURL(gridUrl);
        }

        function onButtonClick(buttonId) {
            if (buttonId == 'btnRefresh') {
                searchValue = '';
                dhxToolbar.setValue('searchText', '');
                loadFarmerContributionsGrid(searchValue);
                loadZIAMISResponsesGrid('');
                //loadNoContext();
            }
        }

        function moduleProgressOn() {
//            dhxLayoutCenter.cells("b").progressOn();
            dhxModuleLayout.cells("a").progressOn();
        }

        function moduleProgressOff() {
//            dhxLayoutCenter.cells("b").progressOff();
            dhxModuleLayout.cells("a").progressOff();
        }

        function displayPaymentSchedule(rowId) {
            dhxLayoutCenter.cells("b").attachURL('<c:url value="produceReceiptPaymentsGrid.jsp"/>?scheduleId=' + rowId);
        }
        
        function updateContributionStatus(contributionId) {
            var url = "<c:url value="actions/actionUpdateContributionStatus.jsp"/>?contributionId=" + contributionId+"&forward=true";
            var ajaxRequest = GetBrowserXMLHttpRequest();
            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function () {
                if (ajaxRequest.readyState === 4) {
                    var response = ajaxRequest.responseText;
                    response = response.trimAll();
                    alert(response);
                    var responseColumns = response.split('|');
                    if (responseColumns.length > 1) {
                        var code = responseColumns[0];
                        var msg;
                        if (code === 0) {
                            alert("Completed successfully.")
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


        function undoContributionStatus(contributionId) {
            var url = "<c:url value="actions/actionUpdateContributionStatus.jsp"/>?contributionId=" + contributionId+"&forward=false";
            var ajaxRequest = GetBrowserXMLHttpRequest();
            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function () {
                if (ajaxRequest.readyState === 4) {
                    var response = ajaxRequest.responseText;
                    response = response.trimAll();
                    alert(response);
                    var responseColumns = response.split('|');
                    if (responseColumns.length > 1) {
                        var code = responseColumns[0];
                        var msg;
                        if (code === 0) {
                            alert("Completed successfully.")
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

</head>
<body onload="setupLayout();">

</body>
</html>