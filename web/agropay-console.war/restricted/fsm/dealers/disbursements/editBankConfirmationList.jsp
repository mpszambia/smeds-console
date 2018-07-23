<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.District" %>
<%@ page import="java.util.ArrayList" %>
<%--
 Created by IntelliJ IDEA.
 User: marcus.achiume
 Date: Oct 1, 2012
 Time: 10:50:59 AM
 To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="util" uri="mps-util" %>

<util:noCache/>

<%
    ArrayList<District> districts = new ArrayList<District>();

    try {
        User currentUser = (User) session.getAttribute(User.SessionAttributeName);
        District district = currentUser.getLocation().getTown().getDistrict();

    } catch (Exception ex) {
        ex.printStackTrace();
    }

    pageContext.setAttribute("districts", districts);

%>

<html>
<head>
    <title> Edit Bank Confirmation ~ ${param.packageName}</title>
    <style type="text/css">
        .tg {
            border-collapse: collapse;
            border-spacing: 0;
            border-color: #ccc;
        }

        .tg th {
            font-family: Tahoma, serif;
            font-size: 11px;
            font-weight: bold;
            padding: 2px 5px;
            border-style: solid;
            border-width: 1px;
            overflow: hidden;
            word-break: normal;
            border-color: #ccc;
            color: #333;
            background-color: #f0f0f0;
        }

        .tg td {
            font-family: Tahoma, serif;
            font-size: 11px;
            padding: 2px 1px;
            border-style: solid;
            border-width: 1px;
            overflow: hidden;
            word-break: normal;
            border-color: #ccc;
            color: #333;
            background-color: #fff;
        }

        .tg .tg-yw4l {
            vertical-align: top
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
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/Alerts.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>

    <script type="text/javascript">

        var dhxExcludedPRCNLayout, dhxIncludedPRCNLayout;
        var dhxBeneficiaryToolbar, dhxConfirmationListToolbar;
        var beneficiarySearchValue = '', includedPRCNDivSearchValue;
        var appSkin = 'dhx_skyblue';
        var color_success = 'green';
        var color_error = 'red';
        var fill_color_warning = 'yellow';
        var fill_color_okay = '';

        function setupLayout() {
            includedPRCNDivSearchValue = '';
            var includedPRCNDivObj = document.getElementById("includedPRCNDiv");
            dhxIncludedPRCNLayout = new dhtmlXLayoutObject(includedPRCNDivObj, "1C", appSkin);
            dhxIncludedPRCNLayout.cells("a").hideHeader();
            dhxConfirmationListToolbar = dhxIncludedPRCNLayout.cells("a").attachToolbar();
            dhxConfirmationListToolbar.setSkin(appSkin);
            setupToolBar(dhxConfirmationListToolbar);
            loadIncludedPRCNGrid(includedPRCNDivSearchValue);

        }

        function setupToolBar(dhxConfirmationListToolbar) {
            dhxConfirmationListToolbar.setIconsPath("<c:url value="/images/icons/" />");
            dhxConfirmationListToolbar.addButton('btnApprove', 1, "Approve", "document_ok.gif", "document_ok.gif");
            dhxConfirmationListToolbar.setItemToolTip('btnApprove', 'Approve Bank Confirmation List');
            dhxConfirmationListToolbar.disableItem('btnApprove');
            dhxConfirmationListToolbar.addSeparator("sep2", 2);
            dhxConfirmationListToolbar.addButton('bntDelete', 3, "Delete", "cross.gif", "cross.gif");
            dhxConfirmationListToolbar.setItemToolTip('bntDelete', 'Delete Bank Confirmation List');
            dhxConfirmationListToolbar.disableItem('bntDelete');
            dhxConfirmationListToolbar.addSeparator("sep4", 4);
            dhxConfirmationListToolbar.addButton('btnClose', 5, "Close", "button_close.gif", "button_cancel.gif");
            dhxConfirmationListToolbar.setItemToolTip('btnClose', 'Close');
            dhxConfirmationListToolbar.addSeparator("sep6", 6);
            dhxConfirmationListToolbar.addButton('btnMessageBoard', 7, "", null, null);
            dhxConfirmationListToolbar.disableItem('btnMessageBoard');
            dhxConfirmationListToolbar.attachEvent("onClick", onButtonClick);
            <c:if test="${param.requiresApproval}">
            dhxConfirmationListToolbar.enableItem('btnApprove');
            dhxConfirmationListToolbar.enableItem('bntDelete');
            </c:if>

        }

        function onButtonClick(buttonId) {
            if (buttonId == 'btnApprove') {
                approveBankConfirmationList();
            } else if (buttonId == 'bntDelete') {
                deleteBankConfirmationList();
            }
            else if (buttonId == 'btnClose') {
                loadNoContext();
            }
        }

        function approveBankConfirmationList() {
            dhxConfirmationListToolbar.disableItem('btnApprove');
            dhxConfirmationListToolbar.disableItem('bntDelete');
            progressOn();
            var url = "<c:url value="actionApproveBankConfirmationList.jsp"/>?bclId=${param.bclId}";
            var ajaxRequest = GetBrowserXMLHttpRequest();
            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function () {
                if (ajaxRequest.readyState == 4) {
                    var response = ajaxRequest.responseText;
                    response = response.trimAll();
                    var resultList = response.split('|');
                    if (resultList.length > 1) {
                        var code = resultList[0];
                        var msg = resultList[1];
                        dhxConfirmationListToolbar.setItemText('btnMessageBoard', msg);
                        if (code == 0) {
                            refreshBCLGrid();
                        } else {
                            dhxConfirmationListToolbar.enableItem('btnApprove');
                            dhxConfirmationListToolbar.enableItem('bntDelete');
                        }
                    }
                }
            };
            progressOff();
            ajaxRequest.open("GET", url, true);
            ajaxRequest.send(null);
        }

        function removePRCNFromBankConfirmationList(prcnId, prcn, name, phone, amount, bank) {
            progressOn();
            var url = "<c:url value="actionRemovePRCNFromBankConfirmationList.jsp"/>?prcnId=" + prcnId;
            var ajaxRequest = GetBrowserXMLHttpRequest();
            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function () {
                if (ajaxRequest.readyState == 4) {
                    var response = ajaxRequest.responseText;
                    response = response.trimAll();
                    var resultList = response.split('|');
                    if (resultList.length > 1) {
                        var code = resultList[0];
                        var msg = resultList[1];
                        if (code == 0) {
                            updateExcludedPRCNTable(prcn, name, phone, amount, bank)
                        } else {
                            dhxConfirmationListToolbar.setItemText('btnMessageBoard', msg);
                        }
                    }
                }
            };
            progressOff();
            ajaxRequest.open("GET", url, true);
            ajaxRequest.send(null);
        }

        function deleteBankConfirmationList() {
            dhxConfirmationListToolbar.disableItem('bntDelete');
            progressOn();

            var url = "<c:url value="actionCancelBankConfirmationList.jsp"/>?bclId=${param.bclId}";
            var ajaxRequest = GetBrowserXMLHttpRequest();

            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function () {
                if (ajaxRequest.readyState == 4) {
                    var response = ajaxRequest.responseText;
                    response = response.trimAll();

                    var resultList = response.split('|');
                    if (resultList.length > 1) {
                        var code = resultList[0];
                        var msg = resultList[1];

                        dhxConfirmationListToolbar.setItemText('btnMessageBoard', msg);

                        if (code == 0) {

                            refreshBCLGrid();

                        } else {

                            dhxConfirmationListToolbar.enableItem('btnApprove');
                            dhxConfirmationListToolbar.enableItem('bntDelete');
                        }

                        progressOff();
                    }

                }
            };
            ajaxRequest.open("GET", url, true);
            ajaxRequest.send(null);
        }

        function beneficiaryHandleEnter(itemId) {
            if (itemId == 'searchText') {

            }
        }

        function onBeneficiaryButtonClick(buttonId) {

            if (buttonId == 'btnRefresh') {
            }
        }

        function isNumberKey(evt) {
            var charCode = (evt.which) ? evt.which : event.keyCode;
            return (charCode <= 31 || charCode == 46 || (charCode >= 48 && charCode <= 57));
        }

        function validCurrency(amt) {
            return amt.match(/^\d*(.\d{0,2})?$/);
        }

        function clearForm(mode) {
            if (mode == 'new') {
                document.getElementById('beneficiaryId').value = '';
                document.getElementById('beneficiaryName').value = '';
                document.getElementById('gender').value = '';
                document.getElementById('nrc').value = '';
                document.getElementById('phoneNumber').value = '';
                document.getElementById('daysWorked').value = '';
                document.getElementById('unitCost').value = '';
                document.getElementById('totalAmount').value = '';
                document.getElementById('messageBoard').innerHTML = '';
                document.getElementById('btnAdd').disabled = false;
            } else {

                document.getElementById('includedPRCNDivId').value = '';
                document.getElementById('beneficiaryIdView').value = '';
                document.getElementById('beneficiaryNameView').value = '';
                document.getElementById('genderView').value = '';
                document.getElementById('nrcView').value = '';
                document.getElementById('phoneNumberView').value = '';
                document.getElementById('daysWorkedView').value = '';
                document.getElementById('unitCostView').value = '';
                document.getElementById('totalAmountView').value = '';
                document.getElementById('messageBoardView').innerHTML = '';
                document.getElementById('btnApprove').disabled = false;
                document.getElementById('btnRemove').disabled = false;
            }
        }

        function includedPRCNDivHandleEnter(itemId) {
            if (itemId == 'searchText') {
                loadIncludedPRCNGrid(itemId.text);
            }
        }

        function onConfirmationListButtonClick(buttonId) {
            if (buttonId == 'btnRefresh') {
                loadIncludedPRCNGrid('');
            }
        }

        function loadIncludedPRCNGrid(includedPRCNDivSearchValue) {
            dhxIncludedPRCNLayout.cells("a").setText("Included PRCNs");
            dhxIncludedPRCNLayout.cells("a").showHeader();
            var gridUrl = "<c:url value="editBankConfirmationListPRCNGrid.jsp"/>?bclId=${param.bclId}&searchValue=" + includedPRCNDivSearchValue;
            dhxIncludedPRCNLayout.cells("a").attachURL(gridUrl);
        }

        function updateExcludedPRCNTable(prcn, name, phone, amount, district) {

            var excludedPRCNView = document.getElementById("excludedPRCNView");
            excludedPRCNView.style.display = "block";
            var excludedPRCNTable = document.getElementById("excludedPRCNTable");
            var tableRef = excludedPRCNTable.getElementsByTagName('tbody')[0];
            // Insert a row in the table in the second row
            var newRow = tableRef.insertRow(2);
            // Insert the cells in the row
            var prcnCell = newRow.insertCell(0);
            var nameCell = newRow.insertCell(1);
            var phoneCell = newRow.insertCell(2);
            var amountCell = newRow.insertCell(3);
            var districtCell = newRow.insertCell(4);

            prcnCell.setAttribute("class", "tg-yw4l");
            nameCell.setAttribute("class", "tg-yw4l");
            phoneCell.setAttribute("class", "tg-yw4l");
            amountCell.setAttribute("class", "tg-yw4l");
            districtCell.setAttribute("class", "tg-yw4l");

            prcnCell.innerHTML = prcn;
            nameCell.innerHTML = name;
            phoneCell.innerHTML = phone;
            amountCell.innerHTML = amount;
            districtCell.innerHTML = district;

            //reduce the height of dhxIncludedPRCNLayout
            var includedPRCNDiv = document.getElementById("includedPRCNDiv");
            var currentHeight = parseInt(includedPRCNDiv.style.height);
            var newHeight = (currentHeight / 100) * 2.5;//I too should lose 3% of my height because my grid has reduce
            newHeight = currentHeight - newHeight;//so subtract it so I adjust accordingly
            newHeight = Math.round(newHeight);
            includedPRCNDiv.style.height = newHeight + "px";
            //refresh the layout to suit the div adjustment
            dhxIncludedPRCNLayout.setSizes();
            if (!dhxConfirmationListToolbar.isEnabled('btnApprove')) {
                dhxConfirmationListToolbar.enableItem('btnApprove');
            }
        }

        function updateConfirmationList() {

            var btnApprove = document.getElementById('btnApprove');
            var btnRemove = document.getElementById('btnRemove');

            progressOn();

            var txtBeneficiaryName = document.getElementById('beneficiaryNameView');
            var txtConfirmationListId = document.getElementById('includedPRCNDivId');
            var txtDistrict = document.getElementById('districtView');
            var txtDaysWorked = document.getElementById('daysWorkedView');
            var txtUnitCost = document.getElementById('unitCostView');
            var txtTotalCost = document.getElementById('totalAmountView');

            var includedPRCNDivId = txtConfirmationListId.value;
            var district = txtDistrict.value;
            var daysWorked = txtDaysWorked.value;
            var unitCost = txtUnitCost.value;
            var totalCost = txtTotalCost.value;

            txtBeneficiaryName.style.backgroundColor = fill_color_okay;
            txtDistrict.style.backgroundColor = fill_color_okay;
            txtDaysWorked.style.backgroundColor = fill_color_okay;
            txtUnitCost.style.backgroundColor = fill_color_okay;
            txtTotalCost.style.backgroundColor = fill_color_okay;

            if (includedPRCNDivId == '' || district == '' ||
                daysWorked == '' || (Number(daysWorked) == 0) || unitCost == '' || (Number(unitCost) == 0) || totalCost == '' || (Number(totalCost) == 0)) {
                if (includedPRCNDivId == '') {
                    txtBeneficiaryName.style.backgroundColor = fill_color_warning;
                }
                if (district == '') {
                    txtDistrict.style.backgroundColor = fill_color_warning;
                }
                if (daysWorked == '' || (Number(daysWorked) == 0)) {
                    txtDaysWorked.style.backgroundColor = fill_color_warning;
                }
                if (unitCost == '' || (Number(unitCost) == 0)) {
                    txtUnitCost.style.backgroundColor = fill_color_warning;
                }
                if (totalCost == '' || (Number(totalCost) == 0)) {
                    txtTotalCost.style.backgroundColor = fill_color_warning;
                }

                btnApprove.disabled = false;
                btnRemove.disabled = false;
                progressOff();
            } else {
                var url = "<c:url value="actionUpdateBankConfirmationList.jsp"/>?includedPRCNDivId=" + includedPRCNDivId + "&district=" + district + "&daysWorked=" + daysWorked + "&unitCost=" + unitCost + "&totalCost=" + totalCost;
                var ajaxRequest = GetBrowserXMLHttpRequest();
                // Create a function that will receive data sent from the server
                ajaxRequest.onreadystatechange = function () {
                    if (ajaxRequest.readyState == 4) {
                        var response = ajaxRequest.responseText;
                        response = response.trimAll();

                        var resultList = response.split('|');
                        if (resultList.length > 1) {
                            var code = resultList[0];
                            var msg = resultList[1];

                            var msgBoard = document.getElementById('messageBoardView');
                            msgBoard.innerHTML = msg;

                            if (code == 0) {

                                msgBoard.style.color = color_success;

                                loadIncludedPRCNGrid('');

                            } else {
                                msgBoard.style.color = color_error;

                                btnApprove.disabled = false;
                                btnRemove.disabled = false;
                            }

                            progressOff();
                        }

                    }
                };
                ajaxRequest.open("GET", url, true);
                ajaxRequest.send(null);
            }
        }

        function removeConfirmationList(bclId) {
            var btnApprove = document.getElementById('btnApprove');
            var btnRemove = document.getElementById('btnRemove');
            progressOn();

            var txtBeneficiaryName = document.getElementById('beneficiaryNameView');
            var txtConfirmationListId = document.getElementById('includedPRCNDivId');

            var includedPRCNDivId = txtConfirmationListId.value;

            txtBeneficiaryName.style.backgroundColor = fill_color_okay;

            if (includedPRCNDivId == '') {
                if (includedPRCNDivId == '') {
                    txtBeneficiaryName.style.backgroundColor = fill_color_warning;
                }

                btnApprove.disabled = false;
                btnRemove.disabled = false;
                progressOff();
            } else {

                var url = "<c:url value="actionRemoveBankConfirmationList.jsp"/>?bclId=" + bclId;
                var ajaxRequest = GetBrowserXMLHttpRequest();

                // Create a function that will receive data sent from the server
                ajaxRequest.onreadystatechange = function () {
                    if (ajaxRequest.readyState == 4) {
                        var response = ajaxRequest.responseText;
                        response = response.trimAll();

                        var resultList = response.split('|');
                        if (resultList.length > 1) {
                            var code = resultList[0];
                            var msg = resultList[1];

                            var msgBoard = document.getElementById('messageBoardView');
                            msgBoard.innerHTML = msg;

                            if (code == 0) {

                                msgBoard.style.color = color_success;

                                loadIncludedPRCNGrid('');

                            } else {
                                msgBoard.style.color = color_error;

                                btnApprove.disabled = false;
                                btnRemove.disabled = false;
                            }

                            progressOff();
                        }

                    }
                };
                ajaxRequest.open("GET", url, true);
                ajaxRequest.send(null);
            }
        }

        function refreshBCLGrid() {
            //parent is viewWorkPackage.jsp
            parent.refreshBCLGrid();
        }

        function loadNoContext() {
            //parent is viewWorkPackage.jsp
            parent.loadNoContext();
        }

        function progressOn() {
            //parent is viewWorkPackage.jsp
            parent.progressOn();
        }

        function progressOff() {
            //parent is viewWorkPackage.jsp
            parent.progressOff();
        }

    </script>

</head>
<body onload="setupLayout();">

<c:set var="districtId" value="-1"/>

<%--Setup dhxConfirmationListToolbar container--%>
<div id="toolBarObj"></div>
<%-- End dhxConfirmationListToolbar container--%>
<%--insert the work sheet div--%>
<div style="position:absolute; width:100%; height:96%; overflow:auto">
    <div id="excludedPRCNView" style="position:relative;display:block; width: 100%;">
        <table class="tg" id="excludedPRCNTable">
            <tr>
                <th align="left" colspan="5" class="tg-yw4l">Excluded Produce Receipt Numbers</th>
            </tr>
            <tr>
                <th class="tg-yw4l">PRCN#</th>
                <th class="tg-yw4l">Name</th>
                <th class="tg-yw4l">Phone</th>
                <th class="tg-yw4l">Total Amount</th>
                <th class="tg-yw4l">District</th>
            </tr>
        </table>
    </div>
    <br/>
    <div id="includedPRCNDiv" style="position:relative;width:98%;height:610px;">
    </div>
    <br/>
</div>
</body>
</html>