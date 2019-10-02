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
    String status = "Subscribe Store Customer";
    String checked = "";
    if(storeCustomerXRef!=null && storeCustomerXRef.isActive()){
        customerId = storeCustomerXRef.getCustomerId();
        if(storeCustomerXRef.objectValid() && customerId < 1){
            subscribed = "unsubscribed";
            status = "Store Customer (Pending synch.)";
        }else{
            status = "Store Customer";
        }
        checked = "checked";
    }else{
        checked = "";
        subscribed = "unsubscribed";
        if(storeCustomerXRef!=null && storeCustomerXRef.getFarmerId()>0){
            status = "Activate Store Customer";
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
    System.out.println("subscribed ==> " + subscribed);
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
    <table style="height:40%;" class="infotableborder" width="100%" border="0" cellspacing="0" cellpadding="0">
        <tr>
            <td>
                <table class="infotable" width="100%" border="0" cellspacing="0" cellpadding="2">
                    <tr>
                        <td valign="top" width="24"><img src="<c:url value="/images/modIcons/${param.moduleIcon}"/>"
                                                         width="24"
                                                         height="24"></td>
                        <td width="100%"><b>${beneficiary.firstName} ${beneficiary.lastName} Profile</b></td>
                    </tr>
                </table>
                <table class="infotable" width="100%" border="0" cellspacing="0" cellpadding="2">
                    <tr>
                        <td align="left" id="MessageBoard" valign="top" colspan="4"></td>
                    </tr>
                    <tr>
                        <td valign="top" colspan="1">
                            <ul>
                                <b>Personal Information:</b>
                                <hr/>
                                <li>&nbsp;&nbsp;Name: ${beneficiary.firstName} ${beneficiary.lastName}</li>
                                <li>&nbsp;&nbsp;NRC: ${beneficiary.NRC}</li>
                                <li>&nbsp;&nbsp;Coop#: ${beneficiary.coopId}</li>
                                <li>
                                    &nbsp;&nbsp;Gender: <%=((Beneficiary) pageContext.getAttribute("beneficiary")).getGender()%>
                                </li>
                                <li>&nbsp;&nbsp;Phone Number: ${beneficiary.activeMobileNumber}</li>
                                <li>&nbsp;&nbsp;Registered Location: ${location.locationName}</li>
                                <li>&nbsp;&nbsp;Registration Date: ${registrationDate}</li>
                                <hr/>
                                <li><input ${storeCustomer} type="checkbox" onclick="registerStoreCustomer();" name="storeCustomer" id="storeCustomer" value="${userType}"><label class="${textColor}" for="storeCustomer">${status}</label><br></li>
                                <hr/>
                                <li>&nbsp;&nbsp;<a onclick="launchDHXWindow(450, 390, '<c:url
                                        value="EditFarmer.jsp"/>', 0, 'Edit Farmer');"
                                                   title="Edit/view the personal information for this farmer.">Edit Farmer Details</a></li>

                            </ul>
                        </td>
                        <td>
                            <ul>
                                <b>Farmer Photo:</b>
                                <hr/>
                                <ol><img alt="${beneficiary.firstName} ${beneficiary.lastName}" src="${farmerImageUrl}">
                                </ol>
                            </ul>

                        </td>
                        <td>
                            <ul>
                                <b>National Registration Card:</b>
                                <hr/>
                                <ol><img alt="${beneficiary.firstName} ${beneficiary.lastName} NRC" src="${nrcImageUrl}">
                                </ol>
                            </ul>
                        </td>
                        <td>&nbsp;</td>
                    </tr>
                </table>
                <c:if test="${isRegisteredWithBank}">
                    <table class="infotable" width="100%" border="0" cellspacing="0" cellpadding="2">
                        <tr>
                            <td valign="top" colspan="2">
                                <ul>
                                    <b>Financial Profile:</b>
                                    <hr/>
                                    <li>&nbsp;&nbsp;Account Number: <b>${account.accountNo}</b></li>
                                    <li>&nbsp;&nbsp;Date Activated: <b>${activationDate}</b></li>
                                    <li>&nbsp;&nbsp;Account Balance: <b>K<fmt:formatNumber
                                            value="${account.summary.accountBalance}"/></b></li>
                                    <li>&nbsp;&nbsp;Total Deposits: <font color="green"> <b>K<fmt:formatNumber
                                            value="${account.summary.totalDeposits}"/></b></font></li>
                                    <li>&nbsp;&nbsp;Total Withdrawals:<font color="red"> <b>K<fmt:formatNumber
                                            value="${account.summary.totalWithdrawals}"/></b></font></li>
                                    <li>&nbsp;&nbsp;Transaction Count: <b><fmt:formatNumber
                                            value="${transactionTotal}"/></b></li>
                                </ul>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top" colspan="2">
                                <ul>
                                    <b>Transaction History:</b>
                                    <hr/>
                                    <c:forEach items="${transactions}" var="transaction" varStatus="outer">
                                        <ol>${outer.index+1}.&nbsp;<%=sdf.format(DateHelper.toDate(((Transaction) pageContext.getAttribute("transaction")).getDate()))%>
                                            - ${transaction.transactionType.value}
                                            - ${transaction.transfer.transferDescription} - ${transaction.amount}</ol>
                                    </c:forEach>

                                </ul>
                            </td>
                        </tr>
                    </table>
                </c:if>
            </td>
        </tr>
    </table>
</div>
<div id="cardManagementToolBarObj"></div>
<div id="gridbox" style="width:100%;height:40%;background-color:rgba(255,255,255,0);margin:0;padding:0"></div>
<div id="infoArea"></div>
<div id="pagingArea"></div>
<br>
</body>
<script type="text/javascript">


    var dhxWins,dhtmlxWin,dhxIssuedCardsGridView;
    var displayRows = 100;
    var brickCount = 20;
    var dataUrl = '<c:url value="../cards/sub_farmer_cards_data.jsp"/>?issued=true&count=' + displayRows;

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

    function setupCardManagementToolbar(toolbar) {

        toolbar.setIconsPath("<c:url value="/images/icons/"/>");
        toolbar.addButton('btnDelete', 0, "Delete", "delete.gif", "delete.gif");
        toolbar.setItemToolTip('btnDelete', 'Delete invalid cards');
        toolbar.addSeparator("sep", 1);
        toolbar.attachEvent("onClick", onButtonClick);

    }

    function deleteInactiveCards(){

        if (confirm('Delete ALL invalid Virtual Cards for this farmer?')) {
            // Save it!
            parent.moduleProgressOn();
            var url = "<c:url value="../cards/actionDeleteInvalidCards.jsp"/>?beneficiaryId=${beneficiary.beneficiaryId}";
            var ajaxRequest = GetBrowserXMLHttpRequest();
            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function () {
                if (ajaxRequest.readyState === 4) {
                    parent.moduleProgressOff();
                    var response = ajaxRequest.responseText;
                    response = response.trim();
                    var resultList = response.split('|');
                    if (resultList.length > 1) {
                        var code = resultList[0];
                        if (code === '0') {
                            //update successful, refresh grid
                            dhxIssuedCardsGridView.clearAll();
                            dhxIssuedCardsGridView.loadXML(dataUrl);
                        } else {
                            //not successful with update, notify beneficiary
                            alert(resultList[1]);
                        }
                    }
                }
            };

            ajaxRequest.open("GET", url, true);
            ajaxRequest.send(null);

        } else {
            // Do nothing!
        }
    }

    function setupIssuedCardsGrid(initialize) {

        if(initialize){
            dhxIssuedCardsGridView = new dhtmlXGridObject('gridbox');
            dhxIssuedCardsGridView.preventIECaching(true);
            dhxIssuedCardsGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxIssuedCardsGridView.setSkin("dhx_skyblue");
            dhxIssuedCardsGridView.setHeader("&nbsp;,Card Number,District,Type,EF11,EF12,Issue Date,Active,Valid <img src='<c:url value="/dhtmlx/datagrid/codebase/imgs/item_chk0_dis.gif" />'>");
            dhxIssuedCardsGridView.setColTypes("img,ro,ro,ro,ro,ro,ro,ro,ch");
            dhxIssuedCardsGridView.setColSorting("na,str,str,str,str,str,str,str");
            dhxIssuedCardsGridView.setInitWidths("30,110,90,70,80,80,130,70,50");
            dhxIssuedCardsGridView.setColAlign("center,left,left,left,left,center,left,left,center");
            dhxIssuedCardsGridView.enablePaging(true, 1000, 200, "pagingArea", true, "infoArea");
            dhxIssuedCardsGridView.setPagingSkin("bricks");

            dhxIssuedCardsGridView.init();
            dhxIssuedCardsGridView.attachEvent("onXLS", dataLoadingStarted);
            dhxIssuedCardsGridView.attachEvent("onXLE", dataLoadingEnded);
            dhxIssuedCardsGridView.attachEvent("onCheck", updateCardValidity);
            dhxIssuedCardsGridView.attachEvent("onHeaderClick", updateBeneficiaryCardsValidity);

        }

        dhxIssuedCardsGridView.clearAll();
        dhxIssuedCardsGridView.loadXML(dataUrl);

    }

    function updateBeneficiaryCardsValidity(){
        parent.moduleProgressOn();
        var url = "<c:url value="../cards/actionUpdateCardValidity.jsp"/>?beneficiaryId=${beneficiary.beneficiaryId}&all=true&validity=false";
        var ajaxRequest = GetBrowserXMLHttpRequest();
        // Create a function that will receive data sent from the server
        ajaxRequest.onreadystatechange = function () {
            if (ajaxRequest.readyState === 4) {
                parent.moduleProgressOff();
                var response = ajaxRequest.responseText;
                response = response.trim();
                var resultList = response.split('|');
                if (resultList.length > 1) {
                    var code = resultList[0];
                    if (code === '0') {
                        //update successful, refresh grid
                        dhxIssuedCardsGridView.clearAll();
                        dhxIssuedCardsGridView.loadXML(dataUrl);
                    } else {
                        //not successful with update, notify beneficiary
                        alert(resultList[1]);
                    }
                }
            }
        };

        ajaxRequest.open("GET", url, true);
        ajaxRequest.send(null);
    }

    function updateCardValidity(rId,cInd,state){

        parent.moduleProgressOn();
        var url = "<c:url value="../cards/actionUpdateCardValidity.jsp"/>?cardId="+rId+"&all=false&validity="+state;
        var ajaxRequest = GetBrowserXMLHttpRequest();
        // Create a function that will receive data sent from the server
        ajaxRequest.onreadystatechange = function () {
            if (ajaxRequest.readyState === 4) {
                parent.moduleProgressOff();
                var response = ajaxRequest.responseText;
                response = response.trim();
                var resultList = response.split('|');
                if (resultList.length > 1) {
                    var code = resultList[0];
                    if (code === '0') {
                        //update successful, refresh grid
                        dhxIssuedCardsGridView.clearAll();
                        dhxIssuedCardsGridView.loadXML(dataUrl);
                    } else {
                        //not successful with update, notify beneficiary
                        alert(resultList[1]);
                    }
                }
            }
        };

        ajaxRequest.open("GET", url, true);
        ajaxRequest.send(null);
    }




    function dataLoadingStarted(grid_obj){

    }

    function dataLoadingEnded(grid_obj) {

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
        } else if (buttonId === 'btnDelete') {
            deleteInactiveCards();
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
    var cardManagementToolBar = new dhtmlXToolbarObject("cardManagementToolBarObj");
    setupToolBar(toolbar);
    setupCardManagementToolbar(cardManagementToolBar);
    setupIssuedCardsGrid(true);

</script>
</html>
