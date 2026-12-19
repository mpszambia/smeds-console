<%@ page import="com.ads.agropay.agrofin.connector.core.dto.transactions.savings.SavingsAccountTransactions" %>
<%@ page import="com.ads.agropay.agrofin.connector.core.dto.transactions.savings.Timeline" %>
<%@ page import="com.ads.agropay.agrofin.connector.core.dto.transactions.savings.Transaction" %>
<%@ page import="com.ads.agropay.agrofin.connector.util.io.DateHelper" %>
<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.BankResource" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.BeneficiaryResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.Location" %>
<%@ page import="com.ads.agropay.persistence.security.views.UserType" %>
<%@ page import="com.ads.agropay.persistence.views.BankAccount" %>
<%@ page import="com.ads.agropay.persistence.views.Beneficiary" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page import="com.ads.agropay.persistence.views.StoreCustomerXRef" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.Date" %>
<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%
    final Long farmerId = Long.valueOf(request.getParameter("farmerId"));
    BeneficiaryResource beneficiaryResource = ConsoleApplicationCore.getInstance().getBeneficiaryResource();
    Beneficiary beneficiary = beneficiaryResource.getFarmerById(farmerId).getPayload();
    String mobile = beneficiary.getActiveMobileNumber();
    session.setAttribute(Beneficiary.class.getName(),beneficiary);
    Location location = ConsoleApplicationCore.getInstance().getLocationResource().getLocation(beneficiary.getRegistrationLocationId()).getPayload();
    session.setAttribute(Beneficiary.class.getName(),beneficiary);
    String beneficiaryNumber = beneficiary.getActiveMobileNumber();
    SavingsAccountTransactions savingsAccountTransactions = new SavingsAccountTransactions();
    Boolean isRegisteredWithBank = false;
    SimpleDateFormat sdf = new SimpleDateFormat("dd/MM/yyyy");
    Date activationDate = null;
    Integer bankClientId = 0;
    RestResponse<Boolean> registeredResponse = new RestResponse<>();
    try {

        BankResource bankResource = ConsoleApplicationCore.getInstance().getBankResource();
        registeredResponse = beneficiaryResource.isRegisteredWithBank(farmerId);
        if (registeredResponse.isSuccess()) {
            isRegisteredWithBank = registeredResponse.getPayload();
            if (isRegisteredWithBank) {
                BankAccount bankAccount =  beneficiary.getBankAccount();
                if(bankAccount!=null) {
                    bankClientId = bankAccount.getBankClientId();
                    pageContext.setAttribute("bankClientId", bankClientId);
                    if(bankClientId > 0) {
                        RestResponse<SavingsAccountTransactions> completeAccountTransactions = beneficiaryResource.getCompleteAccountTransactionsByClientId(bankClientId);
                        if (completeAccountTransactions.isSuccess()) {
                            if (completeAccountTransactions.getPayload() != null) {
                                savingsAccountTransactions = completeAccountTransactions.getPayload();
                            }
                            if (savingsAccountTransactions != null) {
                                Timeline timeLine = savingsAccountTransactions.getTimeline();
                                if (timeLine != null) {
                                    activationDate = DateHelper.toDate(timeLine.getActivatedOnDate());
                                    pageContext.setAttribute("activationDate", sdf.format(activationDate));
                                    session.setAttribute("farmerTransactions", savingsAccountTransactions);
                                    pageContext.setAttribute("transactions", savingsAccountTransactions.getTransactions());
                                    pageContext.setAttribute("transactionTotal", savingsAccountTransactions.getTransactions().size());
                                    pageContext.setAttribute("account", savingsAccountTransactions);

                                }
                            }
                        } else {
                            System.err.println("restResponse ==> " + completeAccountTransactions.getMessage());
                        }
                    }
                }
            }
        } else {
            String message =  registeredResponse.getMessage();
            System.err.println("registeredResponse.getMessage() ==> " +message);
        }

    } catch (Throwable exception) {
        exception.printStackTrace();
    }

    StoreCustomerXRef storeCustomerXRef = beneficiary.getStoreCustomerXRef();

    String subscribed = "subscribed";
    Long customerId = -1L;
    String status = "Active on Marketplace";
    String checked = "";
    if(storeCustomerXRef!=null && storeCustomerXRef.isActive()){
        customerId = storeCustomerXRef.getCustomerId();
        if(storeCustomerXRef.objectValid() && customerId < 1){
            subscribed = "unsubscribed";
            status = "Active on Marketplace (Pending synch.)";
        }else{
            status = "Active on Marketplace";
        }
        checked = "checked";
    }else{
        checked = "";
        subscribed = "unsubscribed";
        if(storeCustomerXRef!=null && storeCustomerXRef.getFarmerId()>0){
            status = "Activate on Marketplace";
        }
    }
    String contextPath = request.getContextPath();
    String serverAddress = request.getServerName();
    String scheme = request.getScheme();
    serverAddress = scheme+"://"+serverAddress+"/"+contextPath+"agropay-persistence/resources/files/download/";
    //change the format for transactions now
    String nrcImageUrl =  serverAddress+farmerId + "/image/NRC";
    String farmerImageUrl = serverAddress + farmerId + "/image/FARMER";

    pageContext.setAttribute("isRegisteredWithBank", isRegisteredWithBank);
    pageContext.setAttribute("beneficiaryNumber", beneficiaryNumber);
    pageContext.setAttribute("beneficiary", beneficiary);
    pageContext.setAttribute("mobile", mobile);
    pageContext.setAttribute("location", location);
    pageContext.setAttribute("registrationDate", sdf.format(beneficiary.getCreationTime()));
    pageContext.setAttribute("farmerId", beneficiary.getBeneficiaryId());
    pageContext.setAttribute("nrcImageUrl", nrcImageUrl);
    pageContext.setAttribute("farmerImageUrl", farmerImageUrl);
    pageContext.setAttribute("userType", UserType.STORE_CUSTOMER);
    pageContext.setAttribute("textColor",subscribed);
    pageContext.setAttribute("storeCustomer", checked);
    pageContext.setAttribute("status", status);


%>
<html>
<head>
    <title>No Context</title>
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

        .subscribed{color:green;}
        .unsubscribed{color:red;}

        .contexticon {
            border-right: 1px #9CBEE7 solid;
        }

        /* Card-based layout styles */
        .profile-container {
            display: flex;
            flex-wrap: wrap;
            gap: 15px;
            padding: 10px;
            background-color: #F7F7FF;
        }

        .profile-card {
            background: white;
            border: 1px solid #9CBEE7;
            border-radius: 4px;
            padding: 15px;
            box-shadow: 0 2px 4px rgba(156, 190, 231, 0.2);
        }

        .profile-card-header {
            font-weight: bold;
            color: #333;
            border-bottom: 2px solid #9CBEE7;
            padding-bottom: 8px;
            margin-bottom: 12px;
            font-size: 14px;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .profile-card-header-link {
            font-size: 12px;
            font-weight: normal;
            color: #0066cc;
            text-decoration: none;
            cursor: pointer;
        }

        .profile-card-header-link:hover {
            text-decoration: underline;
        }

        .profile-card-main {
            flex: 1 1 200px;
            min-width: 200px;
            max-width: 300px;
        }

        .profile-card-image {
            flex: 0 1 250px;
            text-align: center;
        }

        .profile-card-image img {
            max-width: 100%;
            height: auto;
            border: 1px solid #9CBEE7;
            border-radius: 4px;
        }

        .image-error-display {
            padding: 20px;
            background-color: #fff3cd;
            border: 2px solid #ffc107;
            border-radius: 4px;
            text-align: center;
            min-height: 150px;
            display: flex;
            flex-direction: column;
            justify-content: center;
            align-items: center;
        }

        .image-error-title {
            font-weight: bold;
            color: #856404;
            margin-bottom: 10px;
            font-size: 14px;
        }

        .image-error-details {
            font-size: 12px;
            color: #856404;
            font-family: monospace;
            word-break: break-all;
        }

        .image-loading {
            padding: 20px;
            background-color: #e7f3ff;
            border: 2px solid #9CBEE7;
            border-radius: 4px;
            text-align: center;
            min-height: 150px;
            display: flex;
            justify-content: center;
            align-items: center;
            color: #666;
        }

        .profile-info-item {
            padding: 6px 0;
            border-bottom: 1px solid #f0f0f0;
            display: flex;
        }

        .profile-info-item:last-child {
            border-bottom: none;
        }

        .profile-info-label {
            font-weight: bold;
            color: #555;
            min-width: 140px;
        }

        .profile-info-value {
            color: #333;
            flex: 1;
        }

        .profile-action-item {
            padding: 8px 0;
        }

        .profile-action-link {
            color: #0066cc;
            text-decoration: none;
            cursor: pointer;
        }

        .profile-action-link:hover {
            text-decoration: underline;
        }

        .store-customer-checkbox {
            display: flex;
            align-items: center;
            gap: 8px;
            padding: 10px 0;
            border-top: 1px solid #9CBEE7;
            border-bottom: 1px solid #9CBEE7;
        }

        .profile-card-with-photos {
            display: flex;
            gap: 15px;
            flex: 1 1 100%;
        }

        .profile-info-section {
            flex: 1;
        }

        .profile-photos-section {
            display: flex;
            flex-direction: column;
            gap: 15px;
            min-width: 200px;
        }

        .profile-photo-item {
            text-align: center;
        }

        .profile-photo-label {
            font-weight: bold;
            color: #555;
            font-size: 12px;
            margin-bottom: 8px;
            padding-bottom: 6px;
            border-bottom: 1px solid #9CBEE7;
        }

        .profile-photo-item img {
            max-width: 200px;
            width: 100%;
            height: auto;
            border: 1px solid #9CBEE7;
            border-radius: 4px;
            margin-top: 5px;
        }
    </style>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/scripts.js"/>"></script>
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/util.js"/>"></script>
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/ajax.js"/>"></script>

    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlx.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/layout/codebase/skins/dhtmlxlayout_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/windows/codebase/skins/dhtmlxwindows_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">

    <script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcommon.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcontainer.js"/>"></script>

    <%--grid stuff begins here--%>


    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/datagrid/codebase/skins/dhtmlxgrid_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn_bricks.css"/>">

    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgridcell.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_start.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_group.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>

</head>
<c:url var="iconBase" value="/images"/>
<body style="cursor:default" background="<c:url value="/images/body_white.gif"/>" leftmargin="0" topmargin="0"
      marginwidth="0" marginheight="0">
<%--Setup toolbar container--%>
<div id="toolBarObj"></div>
<%-- End toolbar container--%>
<div id="farmerDetailsTable">
    <table class="infotableborder" width="100%" border="0" cellspacing="0" cellpadding="0">
        <tr>
            <td>
                <table class="infotable" width="100%" border="0" cellspacing="0" cellpadding="2">
                    <tr>
                        <td valign="top" width="24"><img src="<c:url value="/images/modIcons/${param.moduleIcon}"/>" width="24" height="24"></td>
                        <td width="100%"><b>${beneficiary.firstName} ${beneficiary.lastName} Profile</b></td>
                    </tr>
                </table>
                <table class="infotable" width="100%" border="0" cellspacing="0" cellpadding="2">
                    <tr>
                        <td align="left" id="MessageBoard" valign="top" colspan="4"></td>
                    </tr>
                </table>

                <!-- Card-based layout -->
                <div class="profile-container">
                    <!-- Personal Information Card -->
                    <div class="profile-card profile-card-main">
                        <div class="profile-card-header">
                            <span>Personal Information</span>
                            <a class="profile-card-header-link" onclick="launchDHXWindow(450, 390, '<c:url value="EditFarmer.jsp"/>', 0, 'Edit Farmer');" title="Edit/view the personal information for this farmer.">Edit Farmer Details</a>
                        </div>
                        <div class="profile-info-item">
                            <span class="profile-info-label">Name:</span>
                            <span class="profile-info-value">${beneficiary.firstName} ${beneficiary.lastName}</span>
                        </div>
                        <div class="profile-info-item">
                            <span class="profile-info-label">NRC:</span>
                            <span class="profile-info-value">${beneficiary.NRC}</span>
                        </div>
                        <div class="profile-info-item">
                            <span class="profile-info-label">Coop#:</span>
                            <span class="profile-info-value">${beneficiary.coopId}</span>
                        </div>
                        <div class="profile-info-item">
                            <span class="profile-info-label">Gender:</span>
                            <span class="profile-info-value"><%=((Beneficiary) pageContext.getAttribute("beneficiary")).getGender()%></span>
                        </div>
                        <div class="profile-info-item">
                            <span class="profile-info-label">Phone Number:</span>
                            <span class="profile-info-value">${beneficiary.activeMobileNumber}</span>
                        </div>
                        <div class="profile-info-item">
                            <span class="profile-info-label">Registered Location:</span>
                            <span class="profile-info-value">${location.locationName}</span>
                        </div>
                        <div class="profile-info-item">
                            <span class="profile-info-label">Registration Date:</span>
                            <span class="profile-info-value">${registrationDate}</span>
                        </div>

                        <div class="store-customer-checkbox">
                            <input ${storeCustomer} type="checkbox" onclick="registerStoreCustomer();" name="storeCustomer" id="storeCustomer" value="${userType}">
                            <label class="${textColor}" for="storeCustomer">${status}</label>
                        </div>
                    </div>

                    <!-- Farmer Photo Card -->
                    <div class="profile-card profile-card-image">
                        <div class="profile-card-header">Farmer Photo</div>
                        <div id="farmerImageContainer">
                            <div class="image-loading">Loading image...</div>
                        </div>
                    </div>

                    <!-- NRC Photo Card -->
                    <div class="profile-card profile-card-image">
                        <div class="profile-card-header">National Registration Card</div>
                        <div id="nrcImageContainer">
                            <div class="image-loading">Loading image...</div>
                        </div>
                    </div>
                </div>
            </td>
        </tr>
    </table>
</div>
<br>
</body>
<script type="text/javascript">

    var dhxWins,dhtmlxWin;

    function setupToolBar(toolbar) {

        toolbar.setIconsPath("<c:url value="/images/icons/"/>");
        toolbar.addButton('btnRegister', 0, "Open Agrofin Account", "credit_card-add.png", "credit_card-add-disabled.png");
        toolbar.setItemToolTip('btnRegister', 'Open an Agrofin account');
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

    function launchDHXWindow(w, h, srcURL, resizable, title) {

        dhxWins = new dhtmlXWindows();
        dhtmlxWin = dhxWins.createWindow("launchWinDialog", 0, 0, w, h);
        dhtmlxWin.attachURL(srcURL);
        dhtmlxWin.setText(title);
        dhtmlxWin.button("park").hide();
        dhtmlxWin.centerOnScreen();
        if (resizable) {
            dhtmlxWin.allowResize();
        }else {
            dhtmlxWin.denyResize();
        }
    }


    function reloadFarmer(userId) {
        parent.reloadFarmer(userId);
    }

    function closeWindow() {
        dhtmlxWin.close();
    }

    function onButtonClick(buttonId) {
        if (buttonId === 'btnSearch') {

        } else if (buttonId === 'btnRegister') {
            registerBankAccount();
        } else if (buttonId === 'btnCancel') {
            parent.closeWindow();
        }
    }

    function registerBankAccount() {
        var mobile = '${mobile}';
        if(mobile.length>0){
        var url = '<c:url value="../actions/ActionCreateFarmerMPowerAccount.jsp?farmerId=${farmerId}&mobile=${mobile}"/>';

        var ajaxRequest = GetBrowserXMLHttpRequest();
        // Create a function that will receive data sent from the server
        ajaxRequest.onreadystatechange = function () {
            if (ajaxRequest.readyState === 4) {
                var response = ajaxRequest.responseText;
                response = response.trim();
                var resultList = response.split('|');
                if (resultList.length > 1) {
                    var code = resultList[0];
                    var messageBoard = document.getElementById("MessageBoard");
                    if (code === '0') {
                        messageBoard.style.color = "green";
                    } else {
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
        }else{
            alert("Cannot register an account without a mobile number.");
        }
    }

    function registerStoreCustomer() {
        var selected = document.getElementById("storeCustomer").checked;
        var url = '<c:url value="../actions/ActionRegisterStoreCustomer.jsp?farmerId=${farmerId}"/>&checked='+selected;

        var ajaxRequest = GetBrowserXMLHttpRequest();
        // Create a function that will receive data sent from the server
        ajaxRequest.onreadystatechange = function () {
            if (ajaxRequest.readyState === 4) {
                var response = ajaxRequest.responseText;
                response = response.trim();
                var resultList = response.split('|');
                if (resultList.length > 1) {
                    var code = resultList[0];
                    var messageBoard = document.getElementById("MessageBoard");
                    if (code === '0') {
                        messageBoard.style.color = "green";
                    } else {
                        messageBoard.style.color = "red";
                    }
                    messageBoard.innerHTML = resultList[1];
                    parent.moduleProgressOff();
                }
            }
        };
        parent.moduleProgressOn();
        ajaxRequest.open("GET", url, true);
        ajaxRequest.send(null);
    }

    var toolbar = new dhtmlXToolbarObject("toolBarObj");
    setupToolBar(toolbar);

    // Image loading with error detection
    function loadImageWithErrorHandling(imageUrl, containerId, imageTitle) {
        var container = document.getElementById(containerId);

        // Create a test request to check the image
        var xhr = new XMLHttpRequest();
        xhr.open('GET', imageUrl, true);
        xhr.responseType = 'blob';

        xhr.onload = function() {
            if (xhr.status === 200) {
                // Image loaded successfully
                var img = document.createElement('img');
                img.src = imageUrl;
                img.alt = imageTitle;
                img.style.maxWidth = '100%';
                img.style.height = 'auto';
                img.style.border = '1px solid #9CBEE7';
                img.style.borderRadius = '4px';

                img.onerror = function() {
                    displayImageError(container, 'Image Load Error',
                        'Status: ' + xhr.status + ' - Image data corrupted or invalid format');
                };

                container.innerHTML = '';
                container.appendChild(img);
            } else {
                displayImageError(container, 'HTTP Error ' + xhr.status,
                    getHttpStatusMessage(xhr.status));
            }
        };

        xhr.onerror = function() {
            displayImageError(container, 'Network Error',
                'Failed to reach the server');
        };

        xhr.ontimeout = function() {
            displayImageError(container, 'Timeout Error',
                'Request timed out');
        };

        xhr.send();
    }

    function displayImageError(container, title, details) {
        container.innerHTML =
            '<div class="image-error-display">' +
            '<div class="image-error-title">' + title + '</div>' +
            '<div class="image-error-details">' + details + '</div>' +
            '</div>';
    }

    function getHttpStatusMessage(status) {
        var messages = {
            400: 'Bad Request - Invalid image type or farmer ID',
            401: 'Unauthorized - Authentication required',
            403: 'Forbidden - Access denied',
            404: 'Not Found - Image does not exist for this farmer',
            500: 'Internal Server Error - Server error while retrieving image',
            502: 'Bad Gateway - Persistence service unavailable',
            503: 'Service Unavailable - Service temporarily unavailable'
        };
        return messages[status] || 'Status Code: ' + status;
    }

    // Load both images when page loads
    window.onload = function() {
        var farmerImageUrl = '${farmerImageUrl}';
        var nrcImageUrl = '${nrcImageUrl}';

        loadImageWithErrorHandling(farmerImageUrl, 'farmerImageContainer', 'Farmer Photo');
        loadImageWithErrorHandling(nrcImageUrl, 'nrcImageContainer', 'NRC Photo');
    };

</script>
</html>
