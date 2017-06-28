<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.OrganizationResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.Location" %>
<%@ page import="com.ads.agropay.persistence.views.Organization" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page import="com.ads.agropay.persistence.views.Town" %>
<%@ page import="com.ads.agropay.persistence.views.enums.LocationType" %>
<%@ page import="com.ads.agropay.persistence.views.enums.OrganizationType" %>
<%@ page import="com.mps.fis.core.dto.transactions.savings.SavingsAccountTransactions" %>
<%@ page import="com.mps.fis.core.util.io.DateHelper" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.Collections" %>
<%@ page import="java.util.Date" %>
<%@ page import="java.util.List" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<%
    SimpleDateFormat sdf = new SimpleDateFormat("dd MMM, yyyy");
    Town town = new Town();
    final Long organizationId = Long.valueOf((request.getParameter("organizationId")));
    OrganizationResource organizationResource = ConsoleApplicationCore.getInstance().getOrganizationResource();
    Organization organization  = organizationResource.getOrganizationById(organizationId).getPayload();
    List<Town> towns = ConsoleApplicationCore.getInstance().getTownResource().getAllTowns().getPayload().getValues();
    List<Location> availableLocations = ConsoleApplicationCore.getInstance().getLocationResource().getLocationsByType(LocationType.HEAD_OFFICE.getType()).getPayload().getValues();
    Location headOffice = organization.getHeadOffice();
    String longitude = "0";
    String latitude = "0";
    String mapTextColor = "";
    Date dateOpened = new Date();
    if(headOffice.objectValid()) {
        long townId = headOffice.getTownId();
        town = ConsoleApplicationCore.getInstance().getTownResource().getTownById(townId).getPayload();
        longitude = headOffice.getLongitude();
        latitude = headOffice.getLatitude();
        mapTextColor = "black";
    }else{
        mapTextColor = "red";
    }
    final Boolean isRegisteredWithBank = organization.hasBankAccount();
    SavingsAccountTransactions savingsAccountTransactions = new SavingsAccountTransactions();
    try{
        if(isRegisteredWithBank) {
            RestResponse<Boolean> registeredResponse = organizationResource.isRegisteredWithBank(organizationId);
            if (registeredResponse.isSuccess()) {
                Long bankClientId = organization.getBankAccount().getBankClientId().longValue();
                RestResponse<SavingsAccountTransactions> completeAccountTransactions = organizationResource.getCompleteAccountTransactionsByClientId(bankClientId.intValue());
                if (completeAccountTransactions.isSuccess()) {
                    if (completeAccountTransactions.getPayload() != null) {
                        savingsAccountTransactions = completeAccountTransactions.getPayload();
                        dateOpened = DateHelper.toDate(savingsAccountTransactions.getTimeline().getActivatedOnDate());

                    }
                } else {
                    System.err.println("restResponse = " + completeAccountTransactions.getMessage());
                }
            } else {
                System.err.println("registeredResponse.getMessage() = " + registeredResponse.getMessage());
            }
        }

    } catch (Throwable exception) {
        exception.printStackTrace();
    }

    pageContext.setAttribute("currentTown", town);
    pageContext.setAttribute("organization", organization);
    pageContext.setAttribute("availableLocations", availableLocations);
    pageContext.setAttribute("towns", towns);
    pageContext.setAttribute("widgetWidth", 48);
    pageContext.setAttribute("active", organization.getActive()?"Yes":"No");
    List<OrganizationType> types = new ArrayList<OrganizationType>();
    Collections.addAll(types, OrganizationType.values());
    pageContext.setAttribute("organizationTypes", types);
    pageContext.setAttribute("isRegisteredWithBank", isRegisteredWithBank);
    pageContext.setAttribute("account", savingsAccountTransactions);
    pageContext.setAttribute("dateOpened", sdf.format(dateOpened));
    pageContext.setAttribute("transactions", savingsAccountTransactions.getTransactions());
    pageContext.setAttribute("transactionTotal", savingsAccountTransactions.getTransactions().size());

    pageContext.setAttribute("widgetWidth", 100);
    pageContext.setAttribute("towns", towns);
    pageContext.setAttribute("longitude", longitude);
    pageContext.setAttribute("latitude", latitude);
    pageContext.setAttribute("displayMap", headOffice.objectValid());
    pageContext.setAttribute("mapTextColor", mapTextColor);



%>

<head>
    <title>No Context</title>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <style>
        .infotable {
            border-right: 5px #F7F7FF solid;
            border-top: 5px #F7F7FF solid;
            border-bottom: 5px #F7F7FF solid;
            background-color: #F7F7FF;
            table-layout: fixed;
        }

        .infotableborder {
            border-left: 1px #9CBEE7 solid;
            border-right: 1px #9CBEE7 solid;
            border-top: 1px #9CBEE7 solid;
            border-bottom: 1px #9CBEE7 solid;
        }

        .contexticon {
            border-right: 1px #9CBEE7 solid;
        }
    </style>
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlx.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/windows/codebase/skins/dhtmlxwindows_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/windows/codebase/skins/dhtmlxwindows_dhx_skyblue.css"/>">


    <script src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>
    <script src="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.js"/>"></script>
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/scripts.js"/>"></script>
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/dhtml-form-scripts.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/datagrid/codebase/skins/dhtmlxgrid_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn_bricks.css"/>">

    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgridcell.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/excells/dhtmlxgrid_excell_combo.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/excells/dhtmlxgrid_excell_grid.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_start.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>
    <script src="http://maps.googleapis.com/maps/api/js?key=AIzaSyBtRZYLOsn5Z9CYixjt9j2NgPyeqkUL8zA"></script>

    <script type="text/javascript">

        var dhxTabbar,applicationLayout, dhtmlxWin, dhxWins,dhxSatelliteDataGridView,dhxBranchesDataGridView, dhxLayout;
        var satelliteRecordsPerPage = 200;
        var satellitePagesToDisplay = 10;

        var branchRecordsPerPage = 200;
        var branchPagesToDisplay = 10;

        var headOfficeLocation = new google.maps.LatLng(${latitude},${longitude});

        function doOnLoad() {
            if(${displayMap}) {
                initializeOrganizationMap();
            }
        }

        function initializeOrganizationMap(){
            var mapProp = {
                center:headOfficeLocation,
                zoom:7,
                mapTypeId:google.maps.MapTypeId.ROADMAP
            };
            var organizationHeadOfficeMap = new google.maps.Map(document.getElementById("organizationHeadOfficeMap"),mapProp);
            var organizationMarker = new google.maps.Marker({
                position:headOfficeLocation,
                animation:google.maps.Animation.DROP
            });
            organizationMarker.setMap(organizationHeadOfficeMap);
            var organizationName = new google.maps.InfoWindow({
                content:"${organization.organizationName}"
            });
            organizationName.open(organizationHeadOfficeMap,organizationMarker);

        }


        function refreshParentGrid() {
            displayLocationFSPGrid(${param.locationId})
        }


        function createNewLocation(organizationId){
            if(organizationId>0){
                //save this field
                var submitUrl = "<c:url value="../actions/actionCreateRetailOutlet.jsp"/>?organizationId=${param.organizationId}";
                var ajaxRequest = GetBrowserXMLHttpRequest();
                // Create a function that will receive data sent from the server
                ajaxRequest.onreadystatechange = function () {
                    if (ajaxRequest.readyState == 4) {
                        moduleProgressOff();
                        var response = ajaxRequest.responseText;
                        response = response.trimAll();
                        var resultList = response.split('|');
                        if (resultList.length > 1) {
                            var code = resultList[0];
                            var newValue = resultList[1];
                            if (code == 0) {
                                //update successful, refresh satellite grid
                                reloadMe(organizationId);
                            }else{
                                //not successful with update, notify user
                            }
                        }

                    }
                };
                ajaxRequest.open("GET", submitUrl, true);
                ajaxRequest.send(null);
                moduleProgressOn();

            }else{
                alert("Enter a value for this field.");
            }
        }

        function reloadMe(organizationId){
            parent.displayDealerDetails(organizationId);
        }

        function saveFieldValue(field){
            var fieldValue = field.value;
            var fieldName = field.id;
            if(fieldValue.length>0){
                disableFieldEditing(field);
                if(ifFieldValueChanged(field,"tempField")){
                    //moduleProgressOn();
                    //save this field
                    var submitUrl = "<c:url value="../actions/actionUpdateAgroDealerAttribute.jsp"/>?organizationId=${param.organizationId}&fieldName="+fieldName+"&fieldValue=" + fieldValue;
                    var ajaxRequest = GetBrowserXMLHttpRequest();
                    // Create a function that will receive data sent from the server
                    ajaxRequest.onreadystatechange = function () {
                        if (ajaxRequest.readyState == 4) {
                            var response = ajaxRequest.responseText;
                            response = response.trimAll();
                            var resultList = response.split('|');
                            if (resultList.length > 1) {
                                var code = resultList[0];
                                var newValue = resultList[1];
                                if (code == 0) {
                                    //update successful, refresh satellite grid
                                    field.style.display = "none";
                                    updateHtmlField(field,newValue,"Html");
                                    //moduleProgressOff();
                                }else{
                                    //not successful with update, notify user
                                }
                            }
                        }
                    };
                    ajaxRequest.open("GET", submitUrl, true);
                    ajaxRequest.send(null);
                }else{
                    alert("Enter a value for this field.");
                }
            }
        }

        function dataLoadingStarted(grid_obj) {
            //parent is sub_confirmations.jsp
            moduleProgressOn();
        }

        function dataLoadingEnded(grid_obj) {
            //parent is sub_confirmations.jsp
            //clearSatelliteCheckBoxes(0);
            //parent is sub_confirmations.jsp
            moduleProgressOff();
        }


        function setupToolBar(toolbar) {

            toolbar.setIconsPath("<c:url value="/images/icons/"/>");
            toolbar.addButton('btnRegister', 0, "Open E-Money Account", "credit_card-add.png", "credit_card-add-disabled.png");
            toolbar.setItemToolTip('btnRegister', 'Open an MPower account');
            toolbar.addSeparator("sep", 1);
            toolbar.disableItem("btnRegister");
            toolbar.addButton('btnCancel', 2, "Cancel", "button_close.gif", "button_close.gif");
            toolbar.setItemToolTip('btnCancel', 'Cancel search');
            toolbar.addSeparator("sep", 3);
            toolbar.attachEvent("onClick", onButtonClick);
            <%
                if(!isRegisteredWithBank){
            %>
            toolbar.enableItem("btnRegister");
            <%
             }
            %>

        }

        function onButtonClick(buttonId) {
            if (buttonId == 'btnSearch') {

            }else if (buttonId == 'btnRegister') {
                registerBankAccount()
            } else if (buttonId == 'btnCancel') {
                parent.closeWindow();
            }
        }

        function registerBankAccount(){
            var url = '<c:url value="../empower-account/ActionCreateOrganizationMPowerAccount.jsp?organizationId=${organization.organizationId}"/>';

            var ajaxRequest = GetBrowserXMLHttpRequest();
            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function () {
                if (ajaxRequest.readyState == 4) {
                    var response = ajaxRequest.responseText;
                    response = response.trimAll();
                    var resultList = response.split('|');
                    if (resultList.length > 1) {
                        var code = resultList[0];
                        var messageBoard = document.getElementById("MessageBoard");
                        if(code==0) {
                            messageBoard.style.color = "green";
                        }else{
                            messageBoard.style.color = "red";
                        }
                        messageBoard.innerHTML = resultList[1];
                        parent.moduleProgressOff();
                        parent.loadFarmersGrid();
                    }
                }
            };
            parent.moduleProgressOn();
            ajaxRequest.open("GET", url, true);
            ajaxRequest.send(null);
        }


        function moduleProgressOn() {
            //parent is sub_confirmations.jsp
            parent.moduleProgressOn();
        }

        function moduleProgressOff() {
            //parent is sub_confirmations.jsp
            parent.moduleProgressOff();
        }
    </script>

</head>
<c:url var="iconBase" value="/images"/>
<body style="cursor:default; background-color:#e6f5fb;"  background="<c:url value="/images/body_white.gif"/>" marginwidth="0" marginheight="0">
<%--Setup toolbar container--%>
<div id="toolBarObj"></div>
<%-- End toolbar container--%>
<input type="hidden" id="tempField" name="tempField" value="0"/>
<table class="infotableborder" width="100%" border="0" cellspacing="0" cellpadding="0">
    <tr>
        <td>
            <table class="infotable" width="100%" border="0" cellspacing="0" cellpadding="2">
                <tr>
                    <td align="left" id="MessageBoard" valign="top" colspan="4"></td>
                </tr>
                <tr>
                    <td  width="100%" colspan="4"><b>${organization.organizationName} Details</b></td>
                </tr>
                <tr>

                    <td style="width: 20%;">
                        <a style="cursor:hand;"
                           onclick="enableFieldEditing('organizationName')"
                           title="Click here to edit the organization name">Organization Name:</a></td>
                    <td valign="top" id="organizationNameHtml">${organization.organizationName}</td>
                    <td >
                        <input style="display: none;"
                               onblur="saveFieldValue(this);"
                               onkeypress="saveFieldOnEnter(event);"
                               class="textfield_effect"
                               onfocus="highlight(event);"
                               type="text"
                               name="organizationName"
                               id="organizationName"
                               value="${organization.organizationName}" maxlength="50">
                    </td>
                    <td style="width:20px;"></td>
                </tr>
                <tr style="vertical-align: top;">

                    <td style="width: 40%; vertical-align: top;">
                        <a style="cursor:hand;"
                           onclick="enableFieldEditing('organizationDescription')"
                           title="Click here to edit the organization name">Description:</a></td>
                    <td valign="top" id="organizationDescriptionHtml">${organization.description}</td>
                    <td>
                        <input style="display: none;"
                               onblur="saveFieldValue(this);"
                               onkeypress="saveFieldOnEnter(event);"
                               class="textfield_effect"
                               onfocus="highlight(event);"
                               type="text"
                               name="organizationDescription"
                               id="organizationDescription"
                               value="${organization.description}" maxlength="50">
                    </td>
                    <td style="width:20px;"></td>
                </tr>
                <tr style="vertical-align: top;">

                    <td style="width: 40%;vertical-align: top;" ><label for="organizationCode">
                        <a style="cursor:hand;" onclick="enableFieldEditing('organizationCode')"
                           title="Click here to edit the organization code">Organization Code:</a></label></td>
                    <td id="organizationCodeHtml">${organization.organizationCode}</td>
                    <td>
                        <input style="display: none;"
                               onblur="saveFieldValue(this);"
                               onkeypress="saveFieldOnEnter(event);"
                               onfocus="highlight(event);"
                               type="text"
                               name="organizationCode"
                               id="organizationCode"
                               value="${organization.organizationCode}" maxlength="50">
                    </td>
                    <td style="width: 20px;"></td>
                </tr>
                <tr style="vertical-align: top;">

                    <td style="width: 40%;vertical-align: top;" >
                        <a style="cursor:hand;"
                           onclick="enableFieldEditing('organizationType')"
                           title="Click here to edit the organization type">Organization Type:</a>
                    </td>
                    <td id="organizationTypeHtml">${organization.organizationType.name}</td>
                    <td>
                        <select style="display: none; vertical-align: top;"
                                onblur="saveFieldValue(this);"
                                onkeypress="saveFieldOnEnter(event);"
                                name="organizationType"
                                id="organizationType">
                            <option value="-1">Select Type</option>
                            <c:forEach items="${organizationTypes}" var="type">
                                <c:set var="selected" value=""/>
                                <c:if test="${type==organization.organizationType}">
                                    <c:set var="selected" value="SELECTED"/>
                                </c:if>
                                <option value="${type.type}" ${selected}>${type.name}</option>
                            </c:forEach>
                        </select>
                    </td>
                    <td style="width: 20px;"></td>
                </tr>
                <tr style="vertical-align: top;">
                    <td style="width: 40%; vertical-align: top;">
                        <a style="cursor:hand;"
                           onclick="enableFieldEditing('organizationHeadOffice')"
                           title="Click here to select the organization office">Head Office:</a></td>
                    <td id="organizationHeadOfficeHtml">${organization.headOffice.locationName},<br>${organization.headOffice.street},<br>${organization.headOffice.townName}</td>
                    <td>
                        <select style="display: none; vertical-align: top;"
                                onblur="saveFieldValue(this);"
                                onkeypress="saveFieldOnEnter(event);"
                                name="organizationHeadOffice"
                                id="organizationHeadOffice">
                            <option value="-1">Select Location</option>
                            <c:forEach items="${availableLocations}" var="location">
                                <c:set var="selected" value=""/>
                                <c:if test="${location.locationId==organization.headOffice.locationId}">
                                    <c:set var="selected" value="SELECTED"/>
                                </c:if>
                                <option value="${location.locationId}" ${selected}>${location.locationName}</option>
                            </c:forEach>
                        </select>
                    </td>
                    <td style="width: 20px;"></td>

                </tr>
                <tr style="vertical-align: top;">
                    <td style="width: 40%;vertical-align: top;"><a style="cursor:hand;" onclick="enableFieldEditing('organizationStatus')"
                                                                   title="Click here to edit the organization status capacity">Active:</a></td>
                    <td id="organizationStatusHtml">${active}</td>
                    <td>
                        <select style="display: none; vertical-align: top;"
                                onblur="saveFieldValue(this);"
                                onkeypress="saveFieldOnEnter(event);"
                                style="width:100px"
                                id="organizationStatus"
                                name="organizationStatus"
                                size="1">
                            <c:choose>
                                <c:when test="${organization.active}">
                                    <option value="true" SELECTED>Yes</option>
                                    <option value="false">No</option>
                                </c:when>
                                <c:otherwise>
                                    <option value="false" SELECTED>No</option>
                                    <option value="true" >Yes</option>
                                </c:otherwise>
                            </c:choose>
                        </select>
                    </td>
                    <td style="width: 20px;"></td>
                </tr>
                <tr>
                    <td colspan="4">
                        <hr/>
                    </td>
                </tr>
                <tr style="vertical-align: top;">
                    <td style="width: 40%;vertical-align: top;" ><label for="pointOfContact">
                        <a style="cursor:hand;" onclick="enableFieldEditing('pointOfContact')"
                           title="Click here to edit the organization code">Point of Contact:</a></label></td>
                    <td id="pointOfContactHtml">${organization.pointOfContact}</td>
                    <td>
                        <input style="display: none;"
                               onblur="saveFieldValue(this);"
                               onkeypress="saveFieldOnEnter(event);"
                               onfocus="highlight(event);"
                               type="text"
                               name="pointOfContact"
                               id="pointOfContact"
                               value="${organization.pointOfContact}" maxlength="50">
                    </td>
                    <td style="width: 20px;"></td>
                </tr>
                <tr style="vertical-align: top;">
                    <td style="width: 40%;vertical-align: top;" ><label for="pocEmail">
                        <a style="cursor:hand;" onclick="enableFieldEditing('pocEmail')"
                           title="Click here to edit the organization code">Contact Email:</a></label></td>
                    <td id="pocEmailHtml">${organization.pointOfContactEmail}</td>
                    <td>
                        <input style="display: none;"
                               onblur="saveFieldValue(this);"
                               onkeypress="saveFieldOnEnter(event);"
                               onfocus="highlight(event);"
                               type="text"
                               name="pocEmail"
                               id="pocEmail"
                               value="${organization.pointOfContactEmail}" maxlength="50">
                    </td>
                    <td style="width: 20px;"></td>
                </tr>
                <tr style="vertical-align: top;">
                    <td style="width: 40%;vertical-align: top;" ><label for="contactNumber">
                        <a style="cursor:hand;" onclick="enableFieldEditing('contactNumber')"
                           title="Click here to edit the organization code">Contact Number:</a></label></td>
                    <td id="contactNumberHtml">${organization.pointOfContactNumber}</td>
                    <td>
                        <input style="display: none;"
                               onblur="saveFieldValue(this);"
                               onkeypress="saveFieldOnEnter(event);"
                               onfocus="highlight(event);"
                               type="text"
                               name="contactNumber"
                               id="contactNumber"
                               value="${organization.pointOfContactNumber}" maxlength="50">
                    </td>
                    <td style="width: 20px;"></td>
                </tr>
                <tr>
                    <td colspan="4">
                        <hr/>
                    </td>
                </tr>
                <c:if test="${isRegisteredWithBank}">
                    <tr>
                    <td valign="top" width="${widgetWidth}%">
                        <table width="100%" border="0" cellspacing="0" cellpadding="0">
                            <tr>
                                <td width="100%" colspan="2"><b>Financial Details</b></td>
                            </tr>
                        </table>
                        <table id=ViewOrganizationFinancialsBox
                               class="findercontexttableborder"
                               width="100%"
                               border="0" cellspacing="0" cellpadding="0">
                            <tr>
                                <td>
                                    <table class="findercontexttable" width="100%" border="0" cellspacing="0" cellpadding="2">
                                        <tr style="vertical-align: top;">
                                            <td style="width: 20px;"></td>
                                            <td style="width: 40%;">Account Number:</td>
                                            <td valign="top">${account.accountNo}</td>
                                        </tr>
                                        <tr style="vertical-align: top;">
                                            <td style="width:20px;"></td>
                                            <td style="width: 40%; vertical-align: top;">Date Activated:</td>
                                            <td>${dateOpened}</td>
                                        </tr>
                                        <tr style="vertical-align: top;">
                                            <td style="width: 20px;"></td>
                                            <td style="width: 40%;vertical-align: top;" >Account Balance:</td>
                                            <td>${account.summary.accountBalance}</td>
                                        </tr>
                                        <tr style="vertical-align: top;">
                                            <td style="width: 20px;"></td>
                                            <td style="width: 40%;vertical-align: top;" >Transaction Count:</td>
                                            <td>${transactionTotal}</td>
                                        </tr>
                                        <tr style="vertical-align: top;">
                                            <td style="width: 20px;"></td>
                                            <td style="width: 40%; vertical-align: top;">Total Deposits:</td>
                                            <td>${account.summary.totalDeposits}</td>
                                        </tr>
                                        <tr style="vertical-align: top;">
                                            <td style="width: 20px;"></td>
                                            <td style="width: 40%;vertical-align: top;">Total Withdrawals:</td>
                                            <td>${account.summary.totalWithdrawals}</td>
                                        </tr>
                                    </table>
                                </td>
                            </tr>
                        </table>
                    </td>
                    </tr>
                    <tr>
                        <td colspan="4">
                            <hr/>
                        </td>
                    </tr>
                </c:if>
            </table>
        </td>
    </tr>
</table>

<BR>
<div id="organizationHeadOfficeMap" style="color:${mapTextColor};width:100%;height:70%;position: relative;float: left;">
    <p>
        <b>&nbsp;&nbsp;Head Office Location Configuration</b>
    </p>
    <ul>
        <li>This organization's Head Office is not configured.</li>
        <li>Please set the Head Office location within AgroPay.</li>
        <li>Assign it location GPS coordinates using the AgroPay Terminal assigned to this location.</li>
    </ul>
</div>
<script type="text/javascript">
    doOnLoad();

    var toolbar = new dhtmlXToolbarObject("toolBarObj");
    setupToolBar(toolbar);
</script>
</body>
