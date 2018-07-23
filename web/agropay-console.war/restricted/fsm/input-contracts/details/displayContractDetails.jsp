<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.views.Contract" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.List" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions"
           prefix="fn" %>

<html>
<head>
    <title>RDA</title>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <style type="text/css">
        .tg {
            border-collapse: collapse;
            border-spacing: 0;
            border-color: #ccc;
        }

        .tg th {
            font-family: Tahoma, serif;
            font-size: 11px;
            padding: 2px 5px;
            overflow: hidden;
            word-break: normal;
            border: 1px solid #ccc;
            font-weight: bold;
            color: #333;
            background-color: #f0f0f0;
        }

        .tg td {
            font-family: Tahoma, serif;
            font-size: 11px;
            padding: 2px 5px;
            overflow: hidden;
            word-break: normal;
            border: 1px solid #ccc;
            color: #333;
            background-color: #fff;
        }

        .tg .tg-yw4l {
            vertical-align: top
        }

        .even {
            background-color: #E6E6FA;
        }

        .uneven {
            background-color: #F0F8FF;
        }

        BODY {
            border: 0;
            margin: 0;
            cursor: default;
        }

        .cashClassification {
            font-family: Tahoma;
            font-weight: bold;
        }

        .valueField {
            font-family: Tahoma;
            font-weight: normal;
        }

        .cashClassification_consolidation {
            font-family: Tahoma;
            font-weight: bold;
            color: #009999;
        }

        .cashClassification_summary {
            font-family: Tahoma;
            font-weight: bold;
            color: #006666;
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
    </style>


    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/datagrid/codebase/skins/dhtmlxgrid_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn_bricks.css"/>">

    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgridcell.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_start.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_group.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_math.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid_export.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/WindowTracking.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/scripts.js"/>"></script>
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/scripts.js"/>"></script>
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/XmlParser.js"/>"></script>
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/util.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/submission.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/gen_Validatorv31.js" />"></script>
    <script type="text/javascript" language="JavaScript">

        var receiveLimitNotExceeded = false;
        var launchWinDhxWins, launchWinDhtmlxWin;
        var myparent;


        function loadDisbursementTransferGrid(tranxNumber) {
            parent.loadDisbursementTransferGrid(tranxNumber);
        }

        function loadParentContext(contextUrl) {
            parent.loadContext(contextUrl);

        }

        function makeServerCall(url) {
            var isProceed = false;
            var ajaxRequest = GetBrowserXMLHttpRequest();
            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function () {

                if (ajaxRequest.readyState == 4) {
                    isProceed = true;
                }
            };
            ajaxRequest.open("GET", url, true);
            ajaxRequest.send(null);

            return isProceed;
        }

        /**
         * Parent is sub_disburse.jsp
         */
        function refreshParentGrid(tranxNumber, searchField, searchMode) {

            if (searchMode != null) {
                searchMode = "";
                searchField = (searchField == null) ? "" : searchField;

                parent.refreshGrid(searchField, searchMode);
            }
            else {
                parent.refreshGrid(tranxNumber);
            }
        }

        function launchDHXWin(w, h, srcURL, resizable, title) {

            launchWinDhxWins = new dhtmlXWindows();
            launchWinDhtmlxWin = launchWinDhxWins.createWindow("launchWinDialog", 0, 0, w, h);

            launchWinDhtmlxWin.attachURL(srcURL);
            launchWinDhtmlxWin.setText(title);
            launchWinDhtmlxWin.button("park").hide();

            if (resizable)
                launchWinDhtmlxWin.allowResize();
            else
                launchWinDhtmlxWin.denyResize();
        }

        function closeWindow() {
            launchWinDhtmlxWin.close();
        }


        /**
         * Initiates the sending of a transfer from the source branch
         * to the destination branch
         */
        function dispatchTransfer() {

            var btn = document.getElementById("btnDispatch");
            toolbar.disableItem('btnDispatch');

            if (document.viewOFRForm.onsubmit()) {
                document.viewOFRForm.submit();

                dispatchTransfer = blockIt();
                return false;
            } else {
                toolbar.enableItem('btnDispatch');
                return false;
            }
        }

        /**
         * Initiates the submission of a transfer from the consultant
         * to the branch manager
         */
        function submitTransferForApproval() {
            toolbar.disableItem('btnSubmit');
            if (document.viewOFRForm.onsubmit()) {
                document.viewOFRForm.submit();

                submitTransferForApproval = blockIt();
                return false;

            } else {
                toolbar.enableItem('btnSubmit');
                return false;
            }
        }

        /**
         * We make the form editable at this point, using the new transfer form as the platform
         */
        function editOFR() {
            var transferId = document.getElementById("transferId").value;
            var url = "";
            <%--var url = '<c:url value="/restricted/modules/transfers/new/newTransfer.jsp"/>?state=';--%>
            window.location.replace(url);
            editOFR = blockIt();
            return false;
        }


    </script>
    <link rel="stylesheet" type="text/css" href="<c:url value="/css/style.css"/>"/>
    <script type="text/javascript">


        function setupToolBar(toolbar) {

            toolbar.setIconsPath("<c:url value="/images/icons/" />");


            toolbar.addButton('btnPrint', 4, "Print", "printer.png", "printer.png");
            toolbar.setItemToolTip('btnPrint', 'Print Transfer');
            toolbar.addSeparator("sep5", 5);

            toolbar.addButton('btnClose', 6, "Close", "button_close.gif", "button_cancel.gif");
            toolbar.setItemToolTip('btnClose', 'Close');
            toolbar.attachEvent("onClick", onButtonClick);
        }


        function onButtonClick(buttonId) {
            switch (buttonId) {
                case "btnSubmit": {
                    submitTransferForApproval();
                }
                    break;
                case "btnEdit": {
                    editOFR();
                }
                    break;
                case "btnDispatch": {
                    dispatchTransfer();
                }
                    break;

                case "btnClose": {
                    parent.loadModuleContext();
                }
                    break;
            }
        }


    </script>
    <%
        Long contractId = Long.valueOf(request.getParameter("contractId"));
        Contract contract = ConsoleApplicationCore.getInstance().getContractResource().getById(contractId).getPayload();
        pageContext.setAttribute("contract", contract);
        List<Contract> syndicates = contract.getSyndicateContracts();
        List<Contract> activeSyndicates = new ArrayList<Contract>();
        if (syndicates != null && syndicates.size() > 0) {
            for (Contract syndicate : syndicates) {
                if (syndicate.isActive()) {
                    activeSyndicates.add(syndicate);
                }
            }
        }
        pageContext.setAttribute("syndicates", activeSyndicates);
    %>

</head>
<body onload="setupSyndicateContractsGrid();">
<div id="divControlForm" style="position:absolute; width:100%; height:100%; overflow:auto; visibility:visible;">
    <form action="#" name="viewOFRForm" id="viewOFRForm" class="mpsform">
        <c:set var="dateFormat" value="dd MMM yyyy HH:mm"/>
        <%--place toolbar here--%>
        <div id="toolBarObj"></div>
        <%--end toolbar--%>
        <%--start form here--%>
        <fieldset style="width:90%;margin-left:8pt;">
            <legend>Contract Details</legend>
            <table id="controlDetailsTable" style="width: 100%;">
                <tr>
                    <td valign="top">

                        <hr width="100%" size="1" style="color:green;" align="center">
                        <table>
                            <tr>
                                <td align="right">
                                    <label><font size="1" face="Tahoma"><b>Contract Number</b>:</font></label>
                                </td>
                                <td align="left">
                                    <label><font size="1" face="Tahoma">${contract.contractNumber}</font></label>

                                </td>
                            </tr>
                            <tr>
                                <td align="right">
                                    <label><font size="1" face="Tahoma"><b>Contract Description</b>:</font></label>
                                </td>
                                <td align="left">
                                    <label><font size="1" face="Tahoma">${contract.contractDescription}</font></label>
                                </td>
                            </tr>
                            <tr>
                                <td align="right">
                                    <label><font size="1" face="Tahoma"><b>Client</b>:</font></label>
                                </td>
                                <td align="left">
                                    <label><font size="1"
                                                 face="Tahoma">${contract.client.organizationName}</font></label>
                                </td>
                            </tr>
                            <tr>
                                <td align="right">
                                    <label><font size="1" face="Tahoma"><b>Contractor </b>:</font></label>
                                </td>
                                <td align="left">
                                    <label><font size="1"
                                                 face="Tahoma">${contract.contractor.organizationName}</font></label>
                                </td>
                            </tr>
                            <tr>
                                <td align="right">
                                    <label><font size="1" face="Tahoma"><b>Contract Type</b>:</font></label>
                                </td>
                                <td align="left">
                                    <label><font size="1"
                                                 face="Tahoma">${contract.contractType.readableValue}</font></label>
                                </td>
                            </tr>
                            <tr>
                                <td align="right">
                                    <label><font size="1" face="Tahoma"><b>Transaction Type</b>:</font></label>
                                </td>
                                <td align="left">
                                    <label><font size="1" face="Tahoma">${contract.transactionType.readableValue}</font></label>
                                </td>
                            </tr>
                            <tr>
                                <td align="right">
                                    <label><font size="1" face="Tahoma"><b>Date of Registration</b>:</font></label>
                                </td>
                                <td align="left">
                                    <label><font size="1" face="Tahoma"><fmt:formatDate
                                            value="${contract.creationTime}"
                                            pattern="${dateFormat}"/></font></label>
                                </td>
                            </tr>
                            <tr>
                                <td align="right">
                                    <label><font size="1" face="Tahoma"><b>Syndicated</b>:</font></label>
                                </td>
                                <td align="left">
                                    <c:choose>
                                        <c:when test="${contract.syndicated}">
                                            <label><font size="1" face="Tahoma">Yes</font></label>
                                        </c:when>
                                        <c:otherwise>
                                            <label><font size="1" face="Tahoma">No</font></label>
                                        </c:otherwise>
                                    </c:choose>
                                </td>
                            </tr>

                        </table>
                    </td>
                    <td valign="top">
                        <hr width="100%" size="1" style="color:green;" align="center">
                        <table>
                            <tr>
                                <td align="right">
                                    <label><font size="1" face="Tahoma"><b>Status</b>:</font></label>
                                </td>
                                <td align="left">
                                    <label><font size="1" face="Tahoma">${contract.contractStatus.readableValue}</font></label>

                                </td>
                            </tr>
                            <tr>
                                <td align="right">
                                    <label><font size="1" face="Tahoma"><b>Service/Product</b>:</font></label>
                                </td>
                                <td align="left">
                                    <label><font size="1"
                                                 face="Tahoma">${contract.productType.readableValue}</font></label>
                                </td>
                            </tr>
                            <tr>
                                <td align="right">
                                    <label><font size="1" face="Tahoma"><b>Unit of Measure</b>:</font></label>
                                </td>
                                <td align="left">
                                    <label><font size="1" face="Tahoma">${contract.uom.readableValue}</font></label>
                                </td>
                            </tr>
                            <tr>
                                <td align="right">
                                    <label><font size="1" face="Tahoma"><b>Unit Price</b>:</font></label>
                                </td>
                                <td align="left">
                                    <label><font size="1"
                                                 face="Tahoma"><fmt:formatNumber type="currency" currencySymbol="K"
                                                                                 value="${contract.unitPrice}"/></font></label>
                                </td>
                            </tr>
                            <tr>
                                <td align="right">
                                    <label><font size="1" face="Tahoma"><b>Contract Volume</b>:</font></label>
                                </td>
                                <td align="left">
                                    <label><font size="1" face="Tahoma"><fmt:formatNumber groupingUsed="true"
                                                                                          value="${contract.contractVolume}"/> ${contract.uom.readableValue}</font></label>
                                </td>
                            </tr>
                            <tr>
                                <td align="right">
                                    <label><font size="1" face="Tahoma"><b> Delivered Volume</b>:</font></label>
                                </td>
                                <td align="left">
                                    <label><font size="1" face="Tahoma"><fmt:formatNumber groupingUsed="true"
                                                                                          value="${contract.deliveredVolume}"/> ${contract.uom.readableValue}</font></label>
                                </td>
                            </tr>
                            <tr>
                                <td align="right">
                                    <label><font size="1" face="Tahoma"><b>Duration (Months)</b>:</font></label>
                                </td>
                                <td align="left">
                                    <label><font size="1" face="Tahoma">${contract.duration}</font></label>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
                <c:if test="${contract.syndicated}">
                    <tr>
                        <td colspan="2">
                            <table>
                                <tr>
                                    <td valign="top" align="right">
                                        <label for="contractSyndicateTable"><font size="1" face="Tahoma"><b>Syndicated
                                            Contracts</b>:</font></label>
                                    </td>
                                    <td width="left">
                                        <table class="tg" id="contractSyndicateTable">
                                            <tr>
                                                <th class="tg-yw4l">Contract</th>
                                                <th class="tg-yw4l">Type</th>
                                                <th class="tg-yw4l">Contractor</th>
                                                <th class="tg-yw4l">Effective Date</th>
                                            </tr>
                                            <tr style="height: 10px;">
                                                <td colspan="4">
                                                </td>
                                            </tr>
                                        </table>
                                    </td>
                                </tr>
                            </table>
                        </td>
                    </tr>
                </c:if>
            </table>
        </fieldset>
    </form>
</div>
<div id="gridbox" style="position:fixed; top: 50%; width:100%; height:40%; visibility:visible;"></div>
<div id="recinfoArea"></div>
<div id="pagingArea"></div>
</body>
<script type="text/javascript">

    var dhxDataGridView;
    var checkBoxColumn = 5;

    function setupSyndicateContractsGrid() {

        <c:if test="${contract.syndicated}"> //only display if the contract is syndicated

        var qString;
        qString = '<c:url value="syndicated_contracts_grid_data.jsp?parentContractId=${contract.contractId}"/>';
        dhxDataGridView = new dhtmlXGridObject('gridbox');
        dhxDataGridView.preventIECaching(true);
        dhxDataGridView.setHeader("&nbsp;,Contract#,Type,Contractor,Client,Syndicated");
        dhxDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
        dhxDataGridView.setSkin("dhx_skyblue");
        dhxDataGridView.setColTypes("img,ro,ro,ro,ro,ch");
        dhxDataGridView.setColSorting("na,str,str,str,str,str");
        dhxDataGridView.setInitWidths("20,100,150,200,150,*");
        dhxDataGridView.setColAlign("left,left,left,left,left,center");
        dhxDataGridView.attachEvent("onCheck", updateContractLinks);
        dhxDataGridView.attachEvent("onXLS", dataLoadingStarted);
        dhxDataGridView.attachEvent("onXLE", dataLoadingEnded);
        dhxDataGridView.init();
        dhxDataGridView.loadXML(qString);

        </c:if>

    }

    function dataLoadingStarted() {

    }

    function dataLoadingEnded() {
        <c:forEach items="${syndicates}" var="syndicatedContract">
        updateContractSyndicateTable('${syndicatedContract.contractNumber}',
            '${syndicatedContract.contractType.readableValue}',
            '${syndicatedContract.contractor.organizationCode}',
            '<fmt:formatDate value="${syndicatedContract.effectiveDate}" />');
        </c:forEach>
    }


    /**
     * Clears the disbursing banks table if it has any values in it
     */
    function clearContractSyndicateTable() {
        var contractSyndicateTable = document.getElementById("contractSyndicateTable");
        var rowCount = contractSyndicateTable.rows.length;
        while (--rowCount) {
            contractSyndicateTable.deleteRow(rowCount);
        }


    }

    function updateContractSyndicateTable(contractNumber, contractType, contractor, effectiveDate) {
        var contractSyndicateTable = document.getElementById("contractSyndicateTable");
        var tableReference = contractSyndicateTable.getElementsByTagName('tbody')[0];
        // Insert a row in the table in the 1st row
        var newRow = tableReference.insertRow(1);
        // Insert the cells in the row
        var contractNumberCell = newRow.insertCell(0);
        var contractTypeCell = newRow.insertCell(1);
        var contractorNameCell = newRow.insertCell(2);
        var productCell = newRow.insertCell(3);

        contractNumberCell.setAttribute("class", "tg-yw4l");
        contractTypeCell.setAttribute("class", "tg-yw4l");
        contractorNameCell.setAttribute("class", "tg-yw4l");
        productCell.setAttribute("class", "tg-yw4l");

        //set values
        contractNumberCell.innerHTML = contractNumber;
        contractTypeCell.innerHTML = contractType;
        contractorNameCell.innerHTML = contractor;
        productCell.innerHTML = effectiveDate;

        /*now adjust the UI*/
        //reduce the height of dhxIncludedPRCNLayout
        var gridboxDiv = document.getElementById("gridbox");
        var currentHeight = parseInt(gridboxDiv.style.height);
        var newHeight = (currentHeight / 100) * 10;//I too should lose 3% of my height because my grid has reduced
        newHeight = currentHeight - newHeight;//so subtract it so I adjust accordingly
        newHeight = Math.round(newHeight);
        gridboxDiv.style.height = newHeight + "px";
        //refresh the layout to suit the div adjustment
        dhxDataGridView.setSizes();
    }

    function clearSatelliteCheckBoxes(state) {
        dhxDataGridView.forEachRow(function (id) {
            var cell = dhxDataGridView.cells(id, checkBoxColumn);
            if (cell.isCheckbox()) {
                cell.setValue(state);
            }
        });
    }


    function updateContractLinks(contractId, columnId, state) {

        var url = "<c:url value="actions/actionUpdateContractLinks.jsp"/>?parentContractId=${contract.contractId}&syndicatedContractId=" + contractId + "&state=" + state;
        var ajaxRequest = GetBrowserXMLHttpRequest();
        moduleProgressOn();
        // Create a function that will receive data sent from the server
        ajaxRequest.onreadystatechange = function () {
            if (ajaxRequest.readyState == 4) {
                var response = ajaxRequest.responseText;
                response = response.trimAll();
                var resultList = response.split('|');
                if (resultList.length > 1) {
                    var code = resultList[0];
                    if (code == 0) {
                        //update successful, refresh satellite grid
                        moduleProgressOff();
                        reloadMe();
                    } else {
                        //not successful with update, notify user
                    }
                }
            }
        };
        ajaxRequest.open("GET", url, true);
        ajaxRequest.send(null);
    }

    function reloadMe() {
        parent.displayCurrentContractForm(${param.contractId});
    }

    function loadNoContext() {
        //parent is sub_confirmations.jsp
        parent.loadNoContext();
    }

    function moduleProgressOn() {
        //parent is sub_confirmations.jsp
        parent.moduleProgressOn();
    }

    function moduleProgressOff() {
        //parent is sub_confirmations.jsp
        parent.moduleProgressOff();
    }


    function displayTicket(ticket) {

        var ticketTable = document.getElementById("ticketTable");
        var tktNumber = document.getElementById("tktNumber");
        tktNumber.innerHTML = ticket;
        //retrieveTicketDetails(ticket);
        ticketTable.style.visibility = "visible";
        parent.hideControlsGrid(200);

    }

    /**
     * Converts number into currency format
     * @param {number} number   Number that should be converted.
     * @param {string} [decimalSeparator]    Decimal separator, defaults to '.'.
     * @param {string} [thousandsSeparator]    Thousands separator, defaults to ','.
     * @param {int} [nDecimalDigits]    Number of decimal digits, defaults to `2`.
     * @return {string} Formatted string (e.g. numberToCurrency(12345.67) returns '12,345.67')
     */
    function numberToCurrency(number, decimalSeparator, thousandsSeparator, nDecimalDigits) {
        //default values
        decimalSeparator = decimalSeparator || '.';
        thousandsSeparator = thousandsSeparator || ',';
        nDecimalDigits = nDecimalDigits == null ? 2 : nDecimalDigits;

        var fixed = number.toFixed(nDecimalDigits), //limit/add decimal digits
            parts = new RegExp('^(-?\\d{1,3})((?:\\d{3})+)(\\.(\\d{' + nDecimalDigits + '}))?$').exec(fixed); //separate begin [$1], middle [$2] and decimal digits [$4]

        if (parts) { //number >= 1000 || number <= -1000
            return parts[1] + parts[2].replace(/\d{3}/g, thousandsSeparator + '$&') + (parts[4] ? decimalSeparator + parts[4] : '');
        } else {
            return fixed.replace('.', decimalSeparator);
        }
    }

    function isBlank(str) {
        return (!str || /^\s*$/.test(str));
    }

    function containsData(data) {
        if (typeof data !== 'object') {
            if (!!data) {
                return false;
            } else {
                return true;
            }
        } else {
            return true;
        }
    }

</script>
</html>

