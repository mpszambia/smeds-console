<%@ page import="com.mps.security.business.SecurityController" %>
<%@ page import="com.mps.security.data.views.District" %>
<%@ page import="com.mps.security.data.views.User" %>
<%@ page import="java.util.ArrayList" %>
<%--
 Created by IntelliJ IDEA.
 User: david.mulenga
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
        District district = currentUser.getDistrict();
        SecurityController securityController = SecurityController.getInstance();

        if(currentUser.isProvincialManagerProxy()){
            districts = securityController.getActiveDistricts();
        }else{
            districts = securityController.getActiveProvincialDistricts(district.getProvinceId());
        }


    } catch (Exception ex) {
        ex.printStackTrace();
    }

    pageContext.setAttribute("districts", districts);

%>

<html>
<head>
<title> Edit Work Package ~ ${param.packageName}</title>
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

var dhxBeneficiaryLayout,dhxWorksheetLayout;
var dhxBeneficiaryToolbar,dhxWorksheetToolbar;
var beneficiarySearchValue = '',worksheetSearchValue;
var appSkin = 'dhx_skyblue';
var color_success = 'green';
var color_error = 'red';
var fill_color_warning = 'yellow';
var fill_color_okay = '';

function setupLayout() {
    var beneficiaryObj = document.getElementById("candidateBeneficiaries");
    dhxBeneficiaryLayout = new dhtmlXLayoutObject(beneficiaryObj, "1C", appSkin);
    dhxBeneficiaryLayout.cells("a").hideHeader();

    dhxBeneficiaryToolbar = dhxBeneficiaryLayout.cells("a").attachToolbar();
    dhxBeneficiaryToolbar.setSkin(appSkin);

    setupBeneficiaryToolBar(dhxBeneficiaryToolbar);

    loadBeneficiaryGrid();

    var worksheetObj = document.getElementById("worksheet");
    dhxWorksheetLayout = new dhtmlXLayoutObject(worksheetObj, "1C", appSkin);
    dhxWorksheetLayout.cells("a").hideHeader();

    dhxWorksheetToolbar = dhxWorksheetLayout.cells("a").attachToolbar();
    dhxWorksheetToolbar.setSkin(appSkin);

    setupWorksheetToolBar(dhxWorksheetToolbar);

    loadWorksheetGrid();


}

function setupToolBar(toolbar) {

    toolbar.setIconsPath("<c:url value="/images/icons/" />");

    toolbar.addButton('btnSubmit', 1, "Submit", "document_out.png", "document_out-inactive.png");
    toolbar.setItemToolTip('btnSubmit', 'Submit Work Package');
    toolbar.addSeparator("sep2", 2);
    toolbar.addButton('btnCancel', 3, "Cancel", "cross.gif", "cross-inactive.gif");
    toolbar.setItemToolTip('btnCancel', 'Cancel Work Package');
    toolbar.addSeparator("sep4", 4);
    toolbar.addButton('btnClose', 5, "Close", "button_close.gif", "button_cancel.gif");
    toolbar.setItemToolTip('btnClose', 'Close');
    toolbar.addSeparator("sep6", 6);
    toolbar.addButton('btnMessageBoard', 7, "", null, null);
    toolbar.disableItem('btnMessageBoard');


    toolbar.attachEvent("onClick", onButtonClick);

}

function onButtonClick(buttonId) {
    if (buttonId == 'btnSubmit') {
        submitWorkPackage();
    } else if (buttonId == 'btnCancel') {
        cancelWorkPackage();
    }
    else if (buttonId == 'btnClose') {
        noContext();
    }
}


function submitWorkPackage() {
    toolbar.disableItem('btnSubmit');
    toolbar.disableItem('btnCancel');

    progressOn();

    var url = "<c:url value="actionSubmitWorkPackage.jsp"/>?packageId=${param.packageId}";
    var ajaxRequest = GetBrowserXMLHttpRequest();

    // Create a function that will receive data sent from the server
    ajaxRequest.onreadystatechange = function() {
        if (ajaxRequest.readyState == 4) {
            var response = ajaxRequest.responseText;
            response = response.trimAll();

            var resultList = response.split('|');
            if (resultList.length > 1) {
                var code = resultList[0];
                var msg = resultList[1];

                toolbar.setItemText('btnMessageBoard', msg);

                if (code == 0) {

                    workPackageGrid();

                } else {

                    toolbar.enableItem('btnSubmit');
                    toolbar.enableItem('btnCancel');
                }

                progressOff();
            }

        }
    };
    ajaxRequest.open("GET", url, true);
    ajaxRequest.send(null);
}

function cancelWorkPackage() {
    toolbar.disableItem('btnSubmit');
    toolbar.disableItem('btnCancel');

    progressOn();

    var url = "<c:url value="actionCancelWorkPackage.jsp"/>?packageId=${param.packageId}";
    var ajaxRequest = GetBrowserXMLHttpRequest();

    // Create a function that will receive data sent from the server
    ajaxRequest.onreadystatechange = function() {
        if (ajaxRequest.readyState == 4) {
            var response = ajaxRequest.responseText;
            response = response.trimAll();

            var resultList = response.split('|');
            if (resultList.length > 1) {
                var code = resultList[0];
                var msg = resultList[1];

                toolbar.setItemText('btnMessageBoard', msg);

                if (code == 0) {

                    workPackageGrid();

                } else {

                    toolbar.enableItem('btnSubmit');
                    toolbar.enableItem('btnCancel');
                }

                progressOff();
            }

        }
    };
    ajaxRequest.open("GET", url, true);
    ajaxRequest.send(null);
}

function setupBeneficiaryToolBar(toolbar) {
    toolbar.setIconsPath("<c:url value="/images/icons/" />");

    toolbar.addButton('btnSearch', 1, "", "view.png", "view.png");
    toolbar.disableItem("btnSearch");
    toolbar.addInput("searchText", 2, "", 200);
    toolbar.setItemToolTip('btnSearch', 'Search for a beneficiary');
    toolbar.setItemToolTip('searchText', 'Type in search value and hit enter');
    toolbar.addSeparator("sep3", 3);
    toolbar.addButton('btnRefresh', 4, "Refresh", "refresh.png", "refresh.png");
    toolbar.setItemToolTip('btnRefresh', 'Refresh the list');


    toolbar.attachEvent("onEnter", beneficiaryHandleEnter);
    toolbar.attachEvent("onEnter", onBeneficiaryButtonClick);
}

function beneficiaryHandleEnter(itemId) {
    if (itemId == 'searchText') {

        loadBeneficiaryGrid();
    }
}


function onBeneficiaryButtonClick(buttonId) {

    if (buttonId == 'btnRefresh') {
        loadBeneficiaryGrid();
    }
}

function loadBeneficiaryGrid() {
    beneficiarySearchValue = dhxBeneficiaryToolbar.getValue('searchText');

    dhxBeneficiaryLayout.cells("a").setText("Registered Beneficiaries");
    dhxBeneficiaryLayout.cells("a").showHeader();

    var gridUrl = "<c:url value="beneficiariesGrid.jsp"/>?packageId=${param.packageId}&searchValue=" + beneficiarySearchValue;

    dhxBeneficiaryLayout.cells("a").attachURL(gridUrl);
}

function displayBeneficiary(beneficiaryDetails) {

    clearForm('new');

    var resultList = beneficiaryDetails.split('*');
    if (resultList.length == 5) {
        var beneficiaryId = resultList[0];
        var name = resultList[1];
        var nrc = resultList[2];
        var phoneNumber = resultList[3];
        var gender = resultList[4];

        document.getElementById('worksheetView').style.display = 'none';

        var divBeneficiaryDetails = document.getElementById('candidateBeneficiaryView');

        document.getElementById('beneficiaryId').value = beneficiaryId;
        document.getElementById('beneficiaryName').value = name;
        document.getElementById('gender').value = gender;
        document.getElementById('nrc').value = nrc;
        document.getElementById('phoneNumber').value = phoneNumber;

        divBeneficiaryDetails.style.display = 'block';

    }
}

function isNumberKey(evt) {
    var charCode = (evt.which) ? evt.which : event.keyCode;
    return (charCode <= 31 || charCode == 46 || (charCode >= 48 && charCode <= 57));
}

function validCurrency(amt) {
    return amt.match(/^\d*(.\d{0,2})?$/);
}

function calculateTotalAmount(mode) {
    if (mode == 'new') {
        var txtDaysWorked = document.getElementById('daysWorked');
        var txtUnitCost = document.getElementById('unitCost');
        var daysWorked = txtDaysWorked.value;
        var unitCost = txtUnitCost.value;

        if (!validCurrency(daysWorked) || !validCurrency(unitCost)) {
            if (!validCurrency(daysWorked)) {
                txtDaysWorked.style.backgroundColor = fill_color_warning;
            }
            if (!validCurrency(unitCost)) {
                txtUnitCost.style.backgroundColor = fill_color_warning;
            }
        } else {

            var totalAmount = Number(daysWorked) * Number(unitCost);

            document.getElementById('totalAmount').value = totalAmount;
        }
    } else {
        var txtDaysWorked = document.getElementById('daysWorkedView');
        var txtUnitCost = document.getElementById('unitCostView');
        var daysWorked = txtDaysWorked.value;
        var unitCost = txtUnitCost.value;

        if (!validCurrency(daysWorked) || !validCurrency(unitCost)) {
            if (!validCurrency(daysWorked)) {
                txtDaysWorked.style.backgroundColor = fill_color_warning;
            }
            if (!validCurrency(unitCost)) {
                txtUnitCost.style.backgroundColor = fill_color_warning;
            }
        } else {

            var totalAmount = Number(daysWorked) * Number(unitCost);

            document.getElementById('totalAmountView').value = totalAmount;
        }
    }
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

        document.getElementById('worksheetId').value = '';
        document.getElementById('beneficiaryIdView').value = '';
        document.getElementById('beneficiaryNameView').value = '';
        document.getElementById('genderView').value = '';
        document.getElementById('nrcView').value = '';
        document.getElementById('phoneNumberView').value = '';
        document.getElementById('daysWorkedView').value = '';
        document.getElementById('unitCostView').value = '';
        document.getElementById('totalAmountView').value = '';
        document.getElementById('messageBoardView').innerHTML = '';
        document.getElementById('btnSave').disabled = false;
        document.getElementById('btnRemove').disabled = false;
    }
}

function addBeneficiary() {

    var btnAdd = document.getElementById('btnAdd');

    btnAdd.disabled = true;

    progressOn();

    var txtBeneficiaryId = document.getElementById('beneficiaryId');
    var txtBeneficiaryName = document.getElementById('beneficiaryName');
    var txtGender = document.getElementById('gender');
    var txtNrc = document.getElementById('nrc');
    var txtPhoneNumber = document.getElementById('phoneNumber');
    var txtDistrict = document.getElementById('district');
    var txtDaysWorked = document.getElementById('daysWorked');
    var txtUnitCost = document.getElementById('unitCost');
    var txtTotalCost = document.getElementById('totalAmount');

    var beneficiaryId = txtBeneficiaryId.value;
    var beneficiaryName = txtBeneficiaryName.value;
    var gender = txtGender.value;
    var nrc = txtNrc.value;
    var phoneNumber = txtPhoneNumber.value;
    var district = txtDistrict.value;
    var daysWorked = txtDaysWorked.value;
    var unitCost = txtUnitCost.value;
    var totalCost = txtTotalCost.value;

    txtBeneficiaryName.style.backgroundColor = fill_color_okay;
    txtGender.style.backgroundColor = fill_color_okay;
    txtNrc.style.backgroundColor = fill_color_okay;
    txtPhoneNumber.style.backgroundColor = fill_color_okay;
    txtDistrict.style.backgroundColor = fill_color_okay;
    txtDaysWorked.style.backgroundColor = fill_color_okay;
    txtUnitCost.style.backgroundColor = fill_color_okay;
    txtTotalCost.style.backgroundColor = fill_color_okay;

    if (beneficiaryId == '' || beneficiaryName == '' || gender == '' || nrc == '' || phoneNumber == '' || district == '' ||
            daysWorked == '' || (Number(daysWorked) == 0) || unitCost == '' || (Number(unitCost) == 0) || totalCost == '' || (Number(totalCost) == 0)) {
        if (beneficiaryId == '') {
            txtBeneficiaryName.style.backgroundColor = fill_color_warning;
        }
        if (beneficiaryName == '') {
            txtBeneficiaryName.style.backgroundColor = fill_color_warning;
        }
        if (gender == '') {
            txtGender.style.backgroundColor = fill_color_warning;
        }
        if (nrc == '') {
            txtNrc.style.backgroundColor = fill_color_warning;
        }
        if (phoneNumber == '') {
            txtPhoneNumber.style.backgroundColor = fill_color_warning;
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

        btnAdd.disabled = false;
        progressOff();
    } else {


        var url = "<c:url value="actionAddWorksheet.jsp"/>?packageId=${param.packageId}&beneficiaryId=" + beneficiaryId + '&beneficiaryName=' + beneficiaryName + "&gender=" + gender + "&nrc=" + nrc
                + "&phoneNumber=" + phoneNumber + "&district=" + district + "&daysWorked=" + daysWorked + "&unitCost=" + unitCost + "&totalCost=" + totalCost;
        var ajaxRequest = GetBrowserXMLHttpRequest();

        // Create a function that will receive data sent from the server
        ajaxRequest.onreadystatechange = function() {
            if (ajaxRequest.readyState == 4) {
                var response = ajaxRequest.responseText;
                response = response.trimAll();

                var resultList = response.split('|');
                if (resultList.length > 1) {
                    var code = resultList[0];
                    var msg = resultList[1];

                    var msgBoard = document.getElementById('messageBoard');
                    msgBoard.innerHTML = msg;

                    if (code == 0) {

                        msgBoard.style.color = color_success;

                        loadBeneficiaryGrid();

                        loadWorksheetGrid();

                    } else {
                        msgBoard.style.color = color_error;

                        btnAdd.disabled = false;
                    }

                    progressOff();
                }

            }
        };
        ajaxRequest.open("GET", url, true);
        ajaxRequest.send(null);
    }
}

function setupWorksheetToolBar(toolbar) {
    toolbar.setIconsPath("<c:url value="/images/icons/" />");

    toolbar.addButton('btnSearch', 1, "", "view.png", "view.png");
    toolbar.disableItem("btnSearch");
    toolbar.addInput("searchText", 2, "", 200);
    toolbar.setItemToolTip('btnSearch', 'Search for a worksheet');
    toolbar.setItemToolTip('searchText', 'Type in search value and hit enter');
    toolbar.addSeparator("sep3", 3);
    toolbar.addButton('btnRefresh', 4, "Refresh", "refresh.png", "refresh.png");
    toolbar.setItemToolTip('btnRefresh', 'Refresh the list');

    toolbar.attachEvent("onEnter", worksheetHandleEnter);
    toolbar.attachEvent("onClick", onWorksheetButtonClick);
}

function worksheetHandleEnter(itemId) {
    if (itemId == 'searchText') {

        loadWorksheetGrid();
    }
}

function onWorksheetButtonClick(buttonId) {

    if (buttonId == 'btnRefresh') {
        loadWorksheetGrid();
    }
}

function loadWorksheetGrid() {
    worksheetSearchValue = dhxWorksheetToolbar.getValue('searchText');

    dhxWorksheetLayout.cells("a").setText("Seleted Beneficiaries");
    dhxWorksheetLayout.cells("a").showHeader();

    var gridUrl = "<c:url value="worksheetsGrid.jsp"/>?packageId=${param.packageId}&searchValue=" + worksheetSearchValue;

    dhxWorksheetLayout.cells("a").attachURL(gridUrl);
}

function displayWorksheet(worksheetDetails) {

    clearForm('edit');

    var resultList = worksheetDetails.split('*');
    if (resultList.length == 9) {
        var worksheetId = resultList[0];
        var districtId = resultList[1];
        var beneficiaryName = resultList[2];
        var nrc = resultList[3];
        var phoneNumber = resultList[4];
        var gender = resultList[5];
        var daysWorked = resultList[6];
        var unitCost = resultList[7];
        var totalAmount = resultList[8];

        document.getElementById('candidateBeneficiaryView').style.display = 'none';

        var divWorksheetView = document.getElementById('worksheetView');

        document.getElementById('worksheetId').value = worksheetId;
        document.getElementById('beneficiaryNameView').value = beneficiaryName;
        document.getElementById('genderView').value = gender;
        document.getElementById('nrcView').value = nrc;
        document.getElementById('phoneNumberView').value = phoneNumber;
        document.getElementById('daysWorkedView').value = daysWorked;
        document.getElementById('unitCostView').value = unitCost;
        document.getElementById('totalAmountView').value = totalAmount;


        var districtView = document.getElementById('districtView');

        var option;

    <c:forEach items="${districts}" var="dstc">

        if ('${dstc.name}' != '') {
            option = document.createElement("option");
            option.setAttribute("value", "${dstc.districtId}");
            option.innerHTML = "${dstc.name}";

            if ('${dstc.districtId}' == districtId) {
                option.setAttribute("selected", "selected");
            }

            districtView.appendChild(option);
        }


    </c:forEach>


        divWorksheetView.style.display = 'block';

    }
}


function updateWorksheet() {

    var btnSave = document.getElementById('btnSave');
    var btnRemove = document.getElementById('btnRemove');

    btnSave.disabled = true;
    btnRemove.disabled = true;

    progressOn();

    var txtBeneficiaryName = document.getElementById('beneficiaryNameView');
    var txtWorksheetId = document.getElementById('worksheetId');
    var txtDistrict = document.getElementById('districtView');
    var txtDaysWorked = document.getElementById('daysWorkedView');
    var txtUnitCost = document.getElementById('unitCostView');
    var txtTotalCost = document.getElementById('totalAmountView');

    var worksheetId = txtWorksheetId.value;
    var district = txtDistrict.value;
    var daysWorked = txtDaysWorked.value;
    var unitCost = txtUnitCost.value;
    var totalCost = txtTotalCost.value;

    txtBeneficiaryName.style.backgroundColor = fill_color_okay;
    txtDistrict.style.backgroundColor = fill_color_okay;
    txtDaysWorked.style.backgroundColor = fill_color_okay;
    txtUnitCost.style.backgroundColor = fill_color_okay;
    txtTotalCost.style.backgroundColor = fill_color_okay;

    if (worksheetId == '' || district == '' ||
            daysWorked == '' || (Number(daysWorked) == 0) || unitCost == '' || (Number(unitCost) == 0) || totalCost == '' || (Number(totalCost) == 0)) {
        if (worksheetId == '') {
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

        btnSave.disabled = false;
        btnRemove.disabled = false;
        progressOff();
    } else {

        var url = "<c:url value="actionUpdateWorksheet.jsp"/>?worksheetId=" + worksheetId + "&district=" + district + "&daysWorked=" + daysWorked + "&unitCost=" + unitCost + "&totalCost=" + totalCost;
        var ajaxRequest = GetBrowserXMLHttpRequest();

        // Create a function that will receive data sent from the server
        ajaxRequest.onreadystatechange = function() {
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

                        loadWorksheetGrid();

                    } else {
                        msgBoard.style.color = color_error;

                        btnSave.disabled = false;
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

function removeWorksheet() {
    var btnSave = document.getElementById('btnSave');
    var btnRemove = document.getElementById('btnRemove');

    btnSave.disabled = true;
    btnRemove.disabled = true;

    progressOn();

    var txtBeneficiaryName = document.getElementById('beneficiaryNameView');
    var txtWorksheetId = document.getElementById('worksheetId');

    var worksheetId = txtWorksheetId.value;

    txtBeneficiaryName.style.backgroundColor = fill_color_okay;

    if (worksheetId == '') {
        if (worksheetId == '') {
            txtBeneficiaryName.style.backgroundColor = fill_color_warning;
        }

        btnSave.disabled = false;
        btnRemove.disabled = false;
        progressOff();
    } else {

        var url = "<c:url value="actionRemoveWorksheet.jsp"/>?worksheetId=" + worksheetId;
        var ajaxRequest = GetBrowserXMLHttpRequest();

        // Create a function that will receive data sent from the server
        ajaxRequest.onreadystatechange = function() {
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

                        loadWorksheetGrid();

                    } else {
                        msgBoard.style.color = color_error;

                        btnSave.disabled = false;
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

function workPackageGrid() {
    //parent is viewWorkPackage.jsp
    parent.workPackageGrid();
}

function noContext() {
    //parent is viewWorkPackage.jsp
    parent.noContext();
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

<%--Setup toolbar container--%>
<div id="toolBarObj"></div>
<%-- End toolbar container--%>

<div style="position:absolute; width:100%; height:96%; overflow:auto">

    <fieldset style="height:180px;">
        <%--<legend>Candidate Beneficiaries</legend>--%>
        <div id="candidateBeneficiaries" style="position:relative;top:5px;left:5; width:98%;height:90%;"></div>
        <br/>

        <div id="candidateBeneficiaryView" style="position:relative;display:none;">
            <table cellpadding="2" cellspacing="2">
                <tr>
                    <td align="right"><label for="beneficiaryName">Name:</label></td>
                    <td><input type="text" id="beneficiaryName" name="beneficiaryName" readonly="true"
                               class="textfield_effect_label">
                        <input type="hidden" id="beneficiaryId" name="beneficiaryId">
                    </td>

                    <td align="right"><label for="gender">Gender:</label></td>
                    <td width="10px"><input type="text" id="gender" name="gender" size="5" readonly="true"
                                            class="textfield_effect_label"></td>

                    <td align="right"><label for="nrc">NRC:</label></td>
                    <td><input type="text" id="nrc" name="nrc" readonly="true" class="textfield_effect_label"></td>

                    <td align="right"><label for="phoneNumber">Phone #:</label></td>
                    <td><input type="text" id="phoneNumber" name="phoneNumber" readonly="true"
                               class="textfield_effect_label"></td>
                    <td>&nbsp;</td>
                    <td>&nbsp;</td>

                </tr>
                <tr>

                    <td align="right"><label for="district">District:</label></td>
                    <td>
                        <select id="district" name="district">
                            <option id="-1" value="">Select District</option>
                            <c:forEach items="${districts}" var="dstct">
                                <option id="${dstct.districtId}" value="${dstct.districtId}">${dstct.name}</option>
                            </c:forEach>
                        </select>
                    </td>

                    <td align="right"><label for="daysWorked">Days Worked:</label></td>
                    <td><input type="text" id="daysWorked" name="daysWorked" size="5"
                               onkeypress="return isNumberKey(this);"
                               onfocus="highlight(this);" onblur="highlight(this);"
                               onkeyup="calculateTotalAmount('new');"></td>

                    <td align="right"><label for="unitCost">Unit Cost:</label></td>
                    <td><input type="text" id="unitCost" name="unitCost"
                               onkeypress="return isNumberKey(this);"
                               onfocus="highlight(this);" onblur="highlight(this);"
                               onkeyup="calculateTotalAmount('new');"></td>

                    <td align="right"><label for="totalAmount">Total Amount:</label></td>
                    <td><input type="text" id="totalAmount" name="totalAmount" readonly="true"
                               class="textfield_effect_label"></td>
                    <td>
                        <button id="btnAdd" name="btnAdd" onclick="addBeneficiary();">Add</button>
                    </td>
                    <td id="messageBoard"></td>
                </tr>
            </table>
        </div>
        <br/>

        <div id="worksheet" style="position:relative;width:98%;height:90%;">

        </div>
        <br/>

        <div id="worksheetView" style="position:relative;display:none;">
            <table cellpadding="2" cellspacing="2">
                <tr>

                    <td align="right"><label for="beneficiaryNameView">Name:</label></td>
                    <td><input type="text" id="beneficiaryNameView" name="beneficiaryNameView" readonly="true"
                               class="textfield_effect_label">
                        <input type="hidden" id="beneficiaryIdView" name="beneficiaryIdView">
                        <input type="hidden" id="worksheetId" name="worksheetId">
                    </td>

                    <td align="right"><label for="genderView">Gender:</label></td>
                    <td><input type="text" id="genderView" name="genderView" size="5" readonly="true"
                               class="textfield_effect_label"></td>

                    <td align="right"><label for="nrcView">NRC:</label></td>
                    <td><input type="text" id="nrcView" name="nrcView" readonly="true" class="textfield_effect_label">
                    </td>

                    <td align="right"><label for="phoneNumberView">Phone #:</label></td>
                    <td><input type="text" id="phoneNumberView" name="phoneNumberView" readonly="true"
                               class="textfield_effect_label"></td>

                </tr>
                <tr>
                    <td align="right"><label for="districtView">District:</label></td>
                    <td>
                        <select id="districtView" name="districtView">
                            <%--<c:forEach items="${districts}" var="dstct">
                                <option id="${dstct.districtId}" value="${dstct.districtId}"
                                <c:if test="${dstct.districtId == districtId}">selected</c:if>${dstct.name}</option>
                            </c:forEach>--%>
                        </select>
                    </td>

                    <td align="right"><label for="daysWorkedView">Days Worked:</label></td>
                    <td><input type="text" id="daysWorkedView" name="daysWorkedView" size="5"
                               onkeypress="return isNumberKey(this);"
                               onfocus="highlight(this);" onblur="highlight(this);"
                               onkeyup="calculateTotalAmount('edit');"></td>

                    <td align="right"><label for="unitCostView">Unit Cost:</label></td>
                    <td><input type="text" id="unitCostView" name="unitCostView"
                               onkeypress="return isNumberKey(this);"
                               onfocus="highlight(this);" onblur="highlight(this);"
                               onkeyup="calculateTotalAmount('edit');"></td>

                    <td align="right"><label for="totalAmountView">Total Amount:</label></td>
                    <td><input type="text" id="totalAmountView" name="totalAmountView" readonly="true"
                               class="textfield_effect_label"></td>


                </tr>

                <tr>
                    <td>
                        <button id="btnSave" name="btnSave" onclick="updateWorksheet();">Save</button>
                    </td>
                    <td>
                        <button id="btnRemove" name="btnRemove" onclick="removeWorksheet();">Remove</button>
                    </td>
                    <td id="messageBoardView"></td>
                </tr>

            </table>
        </div>
    </fieldset>

</div>

</body>
<script type="text/javascript">

    var toolbar = new dhtmlXToolbarObject("toolbarObj");

    setupToolBar(toolbar);

</script>
</html>