<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.BusinessResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="org.joda.time.DateTime" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.Date" %>
<%--
 Created by IntelliJ IDEA.
 User: marcus.achiume
 Date: Oct 1, 2012
 Time: 5:10:13 PM
 To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="util" uri="mps-util" %>

<util:noCache/>

<c:set var="dateFormat" value="yyyy-MM-dd"/>
<c:set var="today" value="<%= new Date() %>"/>

<html>
<head>
    <title></title>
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
    </style>
    <link rel="stylesheet" type="text/css" href="<c:url value="/css/applicationStyle.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout_full.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlx.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/layout/codebase/skins/dhtmlxlayout_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/windows/codebase/skins/dhtmlxwindows_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlxTabbar/codebase/dhtmlxtabbar.css"/>">

    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout_full.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>

    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlxTabbar/codebase/dhtmlxtabbar.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlxTabbar/codebase/dhtmlxtabbar_start.js"/>"></script>

    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/scripts.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>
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
    <script type="text/javascript" src="<c:url value="/javascript/String.prototype.currencyFormat.js"/>"></script>

    <%
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yy HH:mm:ss");
        User currentUser = (User) session.getAttribute(User.SessionAttributeName);
        String contextPath = ConsoleApplicationCore.getInstance().getAgroPayPersistenceURL().toString();
        String createUrl = contextPath + BusinessResource.URI + "/bank-confirmation-list/create/form";
        pageContext.setAttribute("createUrl", createUrl);
        pageContext.setAttribute("currentUser", currentUser);
        DateTime now = new DateTime();
        pageContext.setAttribute("creationTime", dateFormat.format(now.toDate()));
    %>

    <script type="text/javascript">

        var bgWarningColor = 'yellow';
        var bgOkayColor = '';
        var bgSuccessColor = 'green';
        var bgErrorColor = 'red';
        var dhxPRCNDataGridView, dhxProvinceDataGridView, dhxDistrictDataGridView, dhxSatelliteDataGridView;
        var searchValue;
        var prcnRecordsPerPage = 10;
        var prcnPagesToDisplay = 10;
        var satelliteRecordsPerPage = 200;
        var satellitePagesToDisplay = 10;
        var checkBoxColumn = 12;
        var selectedPRCNs = 0;
        var prcnMasterCheckBoxState = false;

        function setupToolBar(toolbar) {

            toolbar.setIconsPath("<c:url value="/images/icons/" />");
            toolbar.addButton('btnSave', 0, "Save", "save.png", "save.png");
            toolbar.setItemToolTip('btnSave', 'Save BCL');
            toolbar.addSeparator("sep", 1);
            toolbar.addButton('btnClose', 2, "Close", "button_close.gif", "button_cancel.gif");
            toolbar.setItemToolTip('btnClose', 'Close');
            toolbar.attachEvent("onClick", onButtonClick);
            toolbar.disableItem("btnSave");

        }

        function onButtonClick(buttonId) {
            if (buttonId == 'btnSave') {
                saveBCL();
            } else if (buttonId == 'btnClose') {
                loadNoContext();
            }
        }

        function saveBCL() {
            var produceReceiptsField = document.getElementById("produceReceipts");
            var disbursementBranchId = document.getElementById("disbursementBranchId");
            if (disbursementBranchId < 1) {
                alert("Please select a disbursing branch from the Satellite's banks.");
                return false;
            }
            if (produceReceiptsField.value.length > 0) {
                moduleProgressOn();
                var regionalOfficeId = document.getElementById('regionalOfficeId').value;
                var branchBankId = document.getElementById('disbursementBranchId').value;
                var produceReceipts = produceReceiptsField.value;
                var url = "<c:url value="actionSaveBankConfirmationList.jsp"/>?produceReceipts=" + produceReceipts + "&disbursementBranchId=" + branchBankId + '&regionalOfficeId=' + regionalOfficeId;
                var ajaxRequest = GetBrowserXMLHttpRequest();
                // Create a function that will receive data sent from the server
                ajaxRequest.onreadystatechange = function () {
                    if (ajaxRequest.readyState == 4) {
                        var response = ajaxRequest.responseText;
                        response = response.trimAll();
                        var resultList = response.split('|');
                        if (resultList.length > 1) {
                            var code = resultList[0];
                            if (code == 0) {
                                var bclCode = resultList[1];
                                var msgBoard = document.getElementById('messageBoard');
                                msgBoard.innerHTML = bclCode;
                                msgBoard.style.color = bgSuccessColor;
                                moduleProgressOff();
                                refreshBCLGrid();
                                loadNoContext();
                            } else {
                                msgBoard.style.color = bgErrorColor;
                                toolbar.enableItem('btnSave');
                            }

                        }
                    }
                };
                ajaxRequest.open("GET", url, true);
                ajaxRequest.send(null);
            } else {
                alert("Please select at least one PRCN to include in this BCL.")
            }
        }

        function populateSatelliteList(field) {
            moduleProgressOn();
            var districtId = field.value;
            var url = "<c:url value="actionRetrieveLocationData.jsp"/>?type=satellites&id=" + districtId;
            var ajaxRequest = GetBrowserXMLHttpRequest();
            var satelliteSelectElement = document.getElementById("satellites");

            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function () {
                if (ajaxRequest.readyState == 4) {
                    var response = ajaxRequest.responseText;
                    response = response.trimAll();
                    var resultList = response.split('|');
                    if (resultList.length > 1) {
                        var code = resultList[0];
                        if (code == 0) {
                            var data = resultList[1];
                            //so the data is a string split by commas, so we split it
                            var provinces = data.split(',');
                            var provinceName, provinceId;
                            var entry, entryList;
                            for (var i = 0; i < provinces.length; i++) {
                                entry = provinces[i];
                                //each entry is a name@id combination, so that needs splitting
                                entryList = entry.split('@');
                                provinceName = entryList[0];
                                provinceId = entryList[1];
                                var option = document.createElement("option");
                                option.text = provinceName;
                                option.value = provinceId;
                                satelliteSelectElement.appendChild(option);
                            }
                        }
                    }
                }
            };
            var select = document.createElement("option");
            select.text = "--Select Satellite--";
            select.value = "-1";
            satelliteSelectElement.appendChild(select);
            moduleProgressOff();
            ajaxRequest.open("GET", url, true);
            ajaxRequest.send(null);
        }

        function populateDistrictList(field) {
            moduleProgressOn();
            var provinceId = field.value;
            var url = "<c:url value="actionRetrieveLocationData.jsp"/>?type=districts&id=" + provinceId;
            var ajaxRequest = GetBrowserXMLHttpRequest();
            var districtSelectElement = document.getElementById("districts");

            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function () {
                if (ajaxRequest.readyState == 4) {
                    var response = ajaxRequest.responseText;
                    response = response.trimAll();
                    var resultList = response.split('|');
                    if (resultList.length > 1) {
                        var code = resultList[0];
                        if (code == 0) {
                            var data = resultList[1];
                            //so the data is a string split by commas, so we split it
                            var provinces = data.split(',');
                            var provinceName, provinceId;
                            var entry, entryList;
                            for (var i = 0; i < provinces.length; i++) {
                                entry = provinces[i];
                                //each entry is a name@id combination, so that needs splitting
                                entryList = entry.split('@');
                                provinceName = entryList[0];
                                provinceId = entryList[1];
                                var option = document.createElement("option");
                                option.text = provinceName;
                                option.value = provinceId;
                                districtSelectElement.appendChild(option);
                            }
                        }
                    }
                }
            };
            var select = document.createElement("option");
            select.text = "--Select District--";
            select.value = "-1";
            districtSelectElement.appendChild(select);
            moduleProgressOff();
            ajaxRequest.open("GET", url, true);
            ajaxRequest.send(null);

        }

        function populateProvinceList() {
            moduleProgressOn();
            var url = "<c:url value="actionRetrieveLocationData.jsp"/>?type=provinces&id=all";
            var ajaxRequest = GetBrowserXMLHttpRequest();
            var provinceSelectElement = document.getElementById("provinces");

            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function () {
                if (ajaxRequest.readyState == 4) {
                    var response = ajaxRequest.responseText;
                    response = response.trimAll();
                    var resultList = response.split('|');
                    if (resultList.length > 1) {
                        var code = resultList[0];
                        if (code == 0) {
                            var data = resultList[1];
                            //so the data is a string split by commas, so we split it
                            var provinces = data.split(',');
                            var provinceName, provinceId;
                            var entry, entryList;
                            for (var i = 0; i < provinces.length; i++) {
                                entry = provinces[i];
                                //each entry is a name@id combination, so that needs splitting
                                entryList = entry.split('@');
                                provinceName = entryList[0];
                                provinceId = entryList[1];
                                var option = document.createElement("option");
                                option.text = provinceName;
                                option.value = provinceId;
                                provinceSelectElement.appendChild(option);
                            }
                        }
                    }
                }
            };
            var select = document.createElement("option");
            select.text = "--Select--";
            select.value = "-1";
            provinceSelectElement.appendChild(select);
            moduleProgressOff();
            ajaxRequest.open("GET", url, true);
            ajaxRequest.send(null);

        }

        function loadSatelliteBanks(satelliteId) {

        }

        function setDisbursementBranchId(checkBox) {

            var bankCheckBoxGroup = document.form1.bankCheckBoxGroup;
            var clickedValue = checkBox.value;
            for (var i = 0; i < bankCheckBoxGroup.length; i++) {
                //what is its value?
                var value = bankCheckBoxGroup[i].value;
                if (clickedValue != value) {
                    //if this is not equal to the checked box, then clear it
                    bankCheckBoxGroup[i].checked = false;
                }
            }
            //now set te disbursement branch
            var bankBranchElement = document.getElementById("bankBranch");
            bankBranchElement.innerHTML = checkBox.text;
            bankBranchElement.style.color = bgSuccessColor;
            var disbursementBranchIdElement = document.getElementById("disbursementBranchId");
            disbursementBranchIdElement.value = clickedValue;
        }

        /**
         * Clears the disbursing banks table if it has any values in it
         */
        function clearDisbursingBanksTable() {
            var disbursingBanksTable = document.getElementById("disbursingBanksTable");
            var rowCount = disbursingBanksTable.rows.length;
            while (--rowCount) {
                disbursingBanksTable.deleteRow(rowCount);
            }


        }

        function updateDisbursingBanksTable(bankName, branchName, branchId, availableFunds) {
            var disbursingBanksTable = document.getElementById("disbursingBanksTable");
            var tableReference = disbursingBanksTable.getElementsByTagName('tbody')[0];
            // Insert a row in the table in the 1st row
            var newRow = tableReference.insertRow(1);
            // Insert the cells in the row
            var bankCell = newRow.insertCell(0);
            var bankBranchCell = newRow.insertCell(1);
            var availableFundsCell = newRow.insertCell(2);
            var checkBoxCell = newRow.insertCell(3);

            bankCell.setAttribute("class", "tg-yw4l");
            bankBranchCell.setAttribute("class", "tg-yw4l");
            availableFundsCell.setAttribute("class", "tg-yw4l");
            checkBoxCell.setAttribute("class", "tg-yw4l");

            //set values
            bankCell.innerHTML = bankName;
            bankBranchCell.innerHTML = branchName;
            availableFundsCell.innerHTML = availableFunds;
            //deal with the checkbox
            var checkBoxInput = document.createElement("input");
            checkBoxInput.type = "checkbox";
            checkBoxInput.name = "bankCheckBoxGroup";
            checkBoxInput.value = branchId;
            checkBoxInput.text = branchName;
            checkBoxCell.appendChild(checkBoxInput);
            checkBoxInput.onclick = function () {
                setDisbursementBranchId(checkBoxInput);
            };
            /*now adjust the UI*/
            //reduce the height of dhxIncludedPRCNLayout
            var prcnGridDiv = document.getElementById("prcnGrid");
            var currentHeight = parseInt(prcnGridDiv.style.height);
            var newHeight = (currentHeight / 100) * 10;//I too should lose 3% of my height because my grid has reduced
            newHeight = currentHeight - newHeight;//so subtract it so I adjust accordingly
            newHeight = Math.round(newHeight);
            prcnGridDiv.style.height = newHeight + "px";
            //refresh the layout to suit the div adjustment
            dhxPRCNDataGridView.setSizes();
        }

        function refreshBCLGrid() {
            parent.refreshBCLGrid();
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

        function setupPendingPRCNGrid(satelliteId) {


            var qString = "<c:url value="retrieve_satellite_uncommitted_prcn_data.jsp"/>?satelliteId=" + satelliteId;
            dhxPRCNDataGridView = new dhtmlXGridObject('prcnGrid');
            dhxPRCNDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxPRCNDataGridView.setHeader("#,&nbsp;,Satellite,PRCN#,Product,Qty,Value,Name, NRC,Account#, Date,Age (days),<img src='<c:url value="/dhtmlx/datagrid/codebase/imgs/item_chk0_dis.gif" />'> Select All");
            dhxPRCNDataGridView.setSkin("dhx_skyblue");
            dhxPRCNDataGridView.setColTypes("ro,img,ro,ro,ro,ro,ro,ro,ro,ro,ro,ro,ch");
            dhxPRCNDataGridView.setColSorting("int,na,str,str,int,str,str,str,str,date,str");
            dhxPRCNDataGridView.setInitWidths("45,20,200,70,70,45,60,110,120,120,120,90,*");
            dhxPRCNDataGridView.setColAlign("right,left,left,left,left,left,left,left,left,left,left,center,left");
            dhxPRCNDataGridView.enablePaging(true, prcnRecordsPerPage, prcnPagesToDisplay, "prcnGridPagingArea", true, "prcnGridRecInfoArea");
            dhxPRCNDataGridView.setPagingSkin("bricks");
            dhxPRCNDataGridView.init();
            dhxPRCNDataGridView.enableAlterCss("even", "uneven");
            dhxPRCNDataGridView.attachEvent("onHeaderClick", selectAllSatellitePRCNs);
            dhxPRCNDataGridView.attachEvent("onRowSelect", doOnPRCNRowSelected);
            dhxPRCNDataGridView.attachEvent("onCheck", doOnPRCNCheck);
            dhxPRCNDataGridView.attachEvent("onXLS", dataLoadingStarted);
            dhxPRCNDataGridView.attachEvent("onXLE", pendingPRCNLoadingEnded);
            dhxPRCNDataGridView.loadXML(qString);
            prcnMasterCheckBoxState = false;

        }

        function selectAllSatellitePRCNs(ind, obj) {
            if (ind == checkBoxColumn) {//checkBoxColumn
                if (prcnMasterCheckBoxState) {
                    prcnMasterCheckBoxState = false;
                    dhxPRCNDataGridView.setColLabel(checkBoxColumn, "<img src='<c:url value="/dhtmlx/datagrid/codebase/imgs/item_chk0.gif" />'> Select All");
                    updateSatellitePRCNCheckBoxes(0);
                } else {
                    prcnMasterCheckBoxState = true;
                    dhxPRCNDataGridView.setColLabel(checkBoxColumn, "<img src='<c:url value="/dhtmlx/datagrid/codebase/imgs/item_chk1.gif" />'> Clear All");
                    updateSatellitePRCNCheckBoxes(1);
                }
            }
        }

        function doOnPRCNCheck(rId, cInd, state) {
            updateBCLSummaryValues(rId, state);
        }

        function updateSatellitePRCNCheckBoxes(state) {
            dhxPRCNDataGridView.forEachRow(function (id) {
                var cell = dhxPRCNDataGridView.cells(id, checkBoxColumn);
                if (cell.isCheckbox()) {
                    cell.setValue(state);
                    updateBCLSummaryValues(id, state);
                }
            });
        }

        function updateBCLSummaryValues(prcnId, state) {

            var produceReceiptsField = document.getElementById("produceReceipts");
            var produceReceiptsValue = produceReceiptsField.value;
            var currentValue = prcnId + ";";

            //now calculate and display the bcl total value
            var bclTotalValueField = document.getElementById("bclTotalValue");
            var prcnTotalCountValueField = document.getElementById("prcnTotalCountValue");
            var bclValueHtmlField = document.getElementById("bclValue");
            var prcnCountHtmlField = document.getElementById("prcnCount");
            var bclTotalValue = bclTotalValueField.value;
            var prcnTotalCountValue = prcnTotalCountValueField.value;
            var amountColumn = 6;
            var prcnAmountCell = dhxPRCNDataGridView.cellById(prcnId, amountColumn);
            var prcnAmount = prcnAmountCell.getValue();
            prcnAmount = prcnAmount.replace(",", "");
            prcnAmount = prcnAmount.replace("K", "");
            var totalSum;
            if (state) {
                //add to the existing
                produceReceiptsValue = produceReceiptsValue.concat(currentValue);
                totalSum = parseInt(prcnAmount, 10) + parseInt(bclTotalValue, 10);
                selectedPRCNs = selectedPRCNs + 1;

            } else {
                //remove from existing
                if (produceReceiptsValue.indexOf(currentValue) > -1) {
                    produceReceiptsValue = produceReceiptsValue.replace(currentValue, '');
                    totalSum = parseInt(bclTotalValue, 10) - parseInt(prcnAmount, 10);
                    selectedPRCNs = selectedPRCNs - 1;
                }
            }
            produceReceiptsField.value = produceReceiptsValue;
            var stringAmt = "" + totalSum;
            bclValueHtmlField.innerHTML = stringAmt.currencyFormat("K", ",", ".");
            prcnCountHtmlField.innerHTML = "" + selectedPRCNs;
            bclTotalValueField.value = totalSum;

        }

        function clearBCLSummaryValues() {
            var produceReceiptsField = document.getElementById("produceReceipts");
            produceReceiptsField.value = "";
            var bclTotalValueField = document.getElementById("bclTotalValue");
            var prcnTotalCountValueField = document.getElementById("prcnTotalCountValue");
            bclTotalValueField.value = 0;
            prcnTotalCountValueField.value = 0;
            var bclValueHtmlField = document.getElementById("bclValue");
            var prcnCountHtmlField = document.getElementById("prcnCount");
            bclValueHtmlField.innerHTML = "K0.00";
            prcnCountHtmlField.innerHTML = "0";
            selectedPRCNs = 0;
            toolbar.disableItem('btnSave');
        }

        function pendingPRCNLoadingEnded(grid_obj) {
            if (dhxPRCNDataGridView.getRowsNum() > 0) {
                dhxPRCNDataGridView.setColLabel(checkBoxColumn, "<img src='<c:url value="/dhtmlx/datagrid/codebase/imgs/item_chk0.gif" />'> Select All");
                toolbar.enableItem('btnSave');
            }
            parent.moduleProgressOff();
        }

        function setupProvinceGrid() {
            searchValue = "${param.searchValue}";
            var qString = "<c:url value="retrieve_province_data.jsp"/>";
            dhxProvinceDataGridView = new dhtmlXGridObject('provinceGrid');

            dhxProvinceDataGridView.setHeader("#,&nbsp;,Select Province, PRCN Count");
            dhxProvinceDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxProvinceDataGridView.setSkin("dhx_skyblue");
            dhxProvinceDataGridView.setColTypes("ro,img,ro,ro");
            dhxProvinceDataGridView.setColSorting("int,na,str,str");
            dhxProvinceDataGridView.setInitWidths("45,20,140,90");
            dhxProvinceDataGridView.setColAlign("right,left,left,center");
            dhxProvinceDataGridView.enableMultiline(true);
            dhxProvinceDataGridView.init();
            dhxProvinceDataGridView.enableAlterCss("even", "uneven");
            dhxProvinceDataGridView.enableAlterCss("even", "uneven");
            dhxProvinceDataGridView.attachEvent("onRowSelect", setupDistrictGrid);
            dhxProvinceDataGridView.attachEvent("onXLS", dataLoadingStarted);
            dhxProvinceDataGridView.attachEvent("onXLE", dataLoadingEnded);
            dhxProvinceDataGridView.loadXML(qString);

        }

        function setupDistrictGrid(provinceId) {

            var qString = "<c:url value="retrieve_district_data.jsp"/>?provinceId=" + provinceId;
            dhxDistrictDataGridView = new dhtmlXGridObject('districtGrid');
            dhxDistrictDataGridView.setHeader("#,&nbsp;,Select District, PRCN Count");
            dhxDistrictDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxDistrictDataGridView.setSkin("dhx_skyblue");
            dhxDistrictDataGridView.setColTypes("ro,img,ro,ro");
            dhxDistrictDataGridView.setColSorting("int,na,str,str");
            dhxDistrictDataGridView.setInitWidths("45,20,150,90");
            dhxDistrictDataGridView.setColAlign("right,left,left,center");
            dhxDistrictDataGridView.init();
            dhxDistrictDataGridView.enableAlterCss("even", "uneven");
            dhxDistrictDataGridView.attachEvent("onRowSelect", setupSatelliteGrid);
            dhxDistrictDataGridView.attachEvent("onXLS", dataLoadingStarted);
            dhxDistrictDataGridView.attachEvent("onXLE", dataLoadingEnded);
            dhxDistrictDataGridView.loadXML(qString);
            if (provinceId != 0) {
                clearSatelliteGrid();
                clearUncommittedPRCNGrid();
                setProvinceRegionalOffice(provinceId);
            }
        }

        function setProvinceRegionalOffice(provinceId) {
            //now make a call to the province-name jsp
            var url = "<c:url value="actionRetrieveRegionalData.jsp"/>?provinceId=" + provinceId;
            var ajaxRequest = GetBrowserXMLHttpRequest();
            var locationName, entry, locationValues, locationId;
            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function () {
                if (ajaxRequest.readyState == 4) {
                    var response = ajaxRequest.responseText;
                    response = response.trimAll();
                    var resultList = response.split('|');
                    if (resultList.length > 1) {
                        var code = resultList[0];
                        if (code == 0) {
                            entry = resultList[1];
                            locationValues = entry.split('@');
                            if (locationValues.length > 1) {
                                locationName = locationValues[0];
                                locationId = locationValues[1];
                            }
                            var regionalOfficeIdField = document.getElementById("regionalOfficeId");
                            regionalOfficeIdField.value = locationId;
                            document.getElementById("regionOffice").innerHTML = locationName;
                            document.getElementById("regionOffice").style.color = bgSuccessColor;
                        } else {
                            //not successful with update, notify user
                            document.getElementById("regionOffice").style.color = bgErrorColor;
                            document.getElementById("regionOffice").innerHTML = resultList[1];
                        }
                    }
                }
            };
            ajaxRequest.open("GET", url, true);
            ajaxRequest.send(null);
        }

        function setupSatelliteGrid(districtId) {
            var qString = "<c:url value="retrieve_satellite_data.jsp"/>?districtId=" + districtId;
            dhxSatelliteDataGridView = new dhtmlXGridObject('satelliteGrid');
            dhxSatelliteDataGridView.setHeader("#,&nbsp;,Select Satellite,PRCN Count,Processed");
            dhxSatelliteDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxSatelliteDataGridView.setSkin("dhx_skyblue");
            dhxSatelliteDataGridView.setColTypes("ro,img,ro,ro,ro");
            dhxSatelliteDataGridView.setColSorting("int,na,str,str,str");
            dhxSatelliteDataGridView.setInitWidths("45,20,250,80,60");
            dhxSatelliteDataGridView.setColAlign("right,left,left,center,center");
            dhxSatelliteDataGridView.enablePaging(true, satelliteRecordsPerPage, satellitePagesToDisplay, "satellitePagingArea", true, "satelliteRecInfoArea");
            dhxSatelliteDataGridView.setPagingSkin("bricks");
            dhxSatelliteDataGridView.init();
            dhxSatelliteDataGridView.enableAlterCss("even", "uneven");
            dhxSatelliteDataGridView.attachEvent("onRowSelect", doOnSatelliteSelection);
            dhxSatelliteDataGridView.attachEvent("onXLS", dataLoadingStarted);
            dhxSatelliteDataGridView.attachEvent("onXLE", satelliteDataLoadingEnded);
            dhxSatelliteDataGridView.loadXML(qString);
            clearUncommittedPRCNGrid();
        }

        function satelliteRowDoubleClicked(rowID, celInd) {
            var cell = dhxSatelliteDataGridView.cells(rowID, 3);
            if (cell.isCheckbox()) {
                cell.setValue(1);
            }
        }

        function satelliteDataLoadingEnded(grid_obj) {
            //parent is sub_confirmations.jsp
            parent.moduleProgressOff();
        }

        function clearSatelliteCheckBoxes(state) {
            dhxSatelliteDataGridView.forEachRow(function (id) {
                var cell = dhxSatelliteDataGridView.cells(id, 4);
                if (cell.isCheckbox()) {
                    cell.setValue(state);
                }
            });
        }

        function clearSatelliteGrid() {
            dhxSatelliteDataGridView.clearAll();
        }

        function clearDistrictGrid() {
            if (dhxDistrictDataGridView) {
                dhxDistrictDataGridView.clearAll();
            }
        }

        function clearUncommittedPRCNGrid() {
            if (dhxPRCNDataGridView) {
                dhxPRCNDataGridView.clearAll();
            }
        }

        function dataLoadingStarted(grid_obj) {
            //parent is sub_confirmations.jsp
            parent.moduleProgressOn();
        }

        function dataLoadingEnded(grid_obj) {
            //parent is sub_confirmations.jsp
            parent.moduleProgressOff();
        }

        function doOnPRCNRowSelected(rowID, celInd) {
            //nothing for now
        }

        /**
         *
         * @param rowID
         * @param cInd
         * @param state
         */
        function doOnSatelliteCheck(rowID, cInd, state) {
            updateSatellitePRCNCheckBoxes(state);
        }

        /**
         *
         * @param satelliteId
         */
        function doOnSatelliteSelection(satelliteId) {
            //clear everything in the table
            clearDisbursingBanksTable();
            setupPendingPRCNGrid(satelliteId);
            clearBCLSummaryValues();
            //now make a call to the service-links jsp
            moduleProgressOn();
            var url = "<c:url value="retrieve_satellite_service_links_data.jsp"/>?satelliteId=" + satelliteId;
            var ajaxRequest = GetBrowserXMLHttpRequest();
            var banks, bank, entryList, bankName, branchName, branchId, balance;
            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function () {
                if (ajaxRequest.readyState == 4) {
                    var response = ajaxRequest.responseText;
                    response = response.trimAll();
                    var resultList = response.split('|');
                    if (resultList.length > 1) {
                        var code = resultList[0];
                        if (code == 0) {
                            //update successful, update table
                            banks = resultList[1].split(';');
                            for (var i = 0; i < banks.length; i++) {
                                bank = banks[i];
                                //each entry is a name@id combination, so that needs splitting
                                entryList = bank.split('@');
                                if (entryList.length > 1) {
                                    bankName = entryList[0];
                                    branchName = entryList[1];
                                    branchId = entryList[2];
                                    balance = entryList[3];
                                    updateDisbursingBanksTable(bankName, branchName, branchId, balance);
                                }
                            }
                            moduleProgressOff();
                        } else {
                            //not successful with update, notify user
                        }
                    }
                }
            };
            ajaxRequest.open("GET", url, true);
            ajaxRequest.send(null);
        }

    </script>
</head>

<body bgcolor="#FFFFFF" text="#000000" leftmargin="0" topmargin="0" marginwidth="0"
      marginheight="0">
<form action="${createUrl}" method="post" name="form1" id="form1">
    <input type="hidden" name="createdBy" id="createdBy" value="${currentUser.userId}"/>
    <input type="hidden" name="regionalOfficeId" id="regionalOfficeId" value="-1"/>
    <input type="hidden" name="disbursementBranchId" id="disbursementBranchId" value="-1"/>
    <input type="hidden" name="produceReceipts" id="produceReceipts" value=""/>
    <input type="hidden" name="bclTotalValue" id="bclTotalValue" value="0"/>
    <input type="hidden" name="prcnTotalCountValue" id="prcnTotalCountValue" value="0"/>
    <%--Setup toolbar container--%>
    <div id="toolBarObj"></div>
    <%-- End toolbar container--%>
    <%--start the worksheet area for this BCL--%>
    <table class="controlbox" width="100%">
        <tr valign="top">
            <td width="50%">
                <fieldset>
                    <legend>New Bank Confirmation List Details :</legend>
                    <table class="fieldbox" width="100%" cellspacing="4" id="editableForm">
                        <tr valign="top">
                            <td style="color:#d40000; border-right: 1px #9CBEE7 solid;">
                                <table>
                                    <tr>
                                        <td align="right">&nbsp;Status:</td>
                                        <td><label id="messageBoard">Pending</label></td>
                                    </tr>
                                    <tr>
                                        <td align="right">
                                            Regional Office:
                                        </td>
                                        <td id="regionOffice" align="left" style="color:#ff840c;">
                                            Select Province from the list below.
                                        </td>
                                    </tr>
                                    <tr>
                                        <td align="right">
                                            Disbursing Branch:
                                        </td>
                                        <td id="bankBranch" align="left" style="color:#ff840c;">
                                            Select the disbursing branch from Satellite Banks Table.
                                        </td>
                                    </tr>
                                    <tr>
                                        <td align="right">
                                            Disbursement Amount:
                                        </td>
                                        <td id="bclValue" width="left">
                                            K0.00
                                        </td>
                                    </tr>
                                    <tr>
                                        <td align="right">
                                            PRCN Count:
                                        </td>
                                        <td id="prcnCount" width="left">0</td>
                                    </tr>
                                    <tr>
                                        <td align="right">
                                            Created By:
                                        </td>
                                        <td id="creator" width="left">
                                            ${currentUser.fullName}
                                        </td>
                                    </tr>
                                    <tr>
                                        <td align="right">
                                            Creation Time:
                                        </td>
                                        <td id="creationTime" width="left">
                                            ${creationTime}
                                        </td>
                                    </tr>
                                </table>
                            </td>
                            <td>
                                <table>
                                    <tr>
                                        <td valign="top" align="right">
                                            <label for="disbursingBanksTable">Satellite Banks:</label>
                                        </td>
                                        <td width="left">
                                            <table class="tg" id="disbursingBanksTable">
                                                <tr>
                                                    <th class="tg-yw4l">Bank</th>
                                                    <th class="tg-yw4l">Branch</th>
                                                    <th class="tg-yw4l">Available Funds</th>
                                                    <th class="tg-yw4l">Select</th>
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
                    </table>
                </fieldset>
            </td>
        </tr>
    </table>
    <%--End the worksheet area for this bcl--%>
    <div id="provinceGrid" style="width:28%;height:30%;background-color:white;position: relative; float: left;"></div>
    <div id="districtGrid" style="width:28%;height:30%;background-color:white;position: relative;float: left;"></div>
    <div id="satelliteGrid" style="width:42%;height:30%;background-color:white;position: relative;float: left;"></div>
    <div id="satelliteRecInfoArea"></div>
    <div id="satellitePagingArea" style="width:44%;height:5%;position: relative;float: right;"></div>
    <div id="prcnGrid" style="width:100%;height:30%;background-color:white;"></div>
    <div id="prcnGridRecInfoArea"></div>
    <div id="prcnGridPagingArea"></div>
</form>
</body>
<script type="text/javascript">

    var toolbar = new dhtmlXToolbarObject("toolBarObj");
    setupToolBar(toolbar);
    setupProvinceGrid();
    setupDistrictGrid(0);
    setupSatelliteGrid(0);
    setupPendingPRCNGrid(0);

</script>
</html>