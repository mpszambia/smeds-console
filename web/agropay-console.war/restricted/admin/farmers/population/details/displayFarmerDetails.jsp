<%@ page import="com.ads.agropay.agrofin.connector.core.dto.transactions.savings.SavingsAccountTransactions" %>
<%@ page import="com.ads.agropay.agrofin.connector.core.dto.transactions.savings.Timeline" %>
<%@ page import="com.ads.agropay.agrofin.connector.core.dto.transactions.savings.Transaction" %>
<%@ page import="com.ads.agropay.agrofin.connector.util.io.DateHelper" %>
<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.BankResource" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.BeneficiaryResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.Location" %>
<%@ page import="com.ads.agropay.persistence.views.BankAccount" %>
<%@ page import="com.ads.agropay.persistence.views.Beneficiary" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.Date" %>
<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%
    final Long farmerId = Long.valueOf(request.getParameter("farmerId"));
    BeneficiaryResource beneficiaryResource = ConsoleApplicationCore.getInstance().getBeneficiaryResource();
    Beneficiary beneficiary = beneficiaryResource.getFarmerById(farmerId).getPayload();
    System.out.println("beneficiary.toXML() ==> " + beneficiary.toXML());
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
                System.out.println("bankAccount.toXML() = " + bankAccount.toXML());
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


    //change the format for transactions now
    String serverUrl = ConsoleApplicationCore.getInstance().getAgroPayPersistenceURL().toString();
    String nrcImageUrl = serverUrl + "/resources/files/download/" + farmerId + "/image/NRC";
    String farmerImageUrl = serverUrl + "/resources/files/download/" + farmerId + "/image/FARMER";

    pageContext.setAttribute("isRegisteredWithBank", isRegisteredWithBank);
    pageContext.setAttribute("beneficiaryNumber", beneficiaryNumber);
    pageContext.setAttribute("beneficiary", beneficiary);
    pageContext.setAttribute("location", location);
    pageContext.setAttribute("registrationDate", sdf.format(beneficiary.getCreationTime()));
    pageContext.setAttribute("farmerId", beneficiary.getBeneficiaryId());
    pageContext.setAttribute("nrcImageUrl", nrcImageUrl);
    pageContext.setAttribute("farmerImageUrl", farmerImageUrl);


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

        .contexticon {
            border-right: 1px #9CBEE7 solid;
        }
    </style>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/scripts.js"/>"></script>
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/util.js"/>"></script>
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/windows/codebase/skins/dhtmlxwindows_dhx_skyblue.css"/>">

    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/windows/codebase"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/submission.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/scripts.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/gen_Validatorv31.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/popcalendar.js"/>"></script>

</head>
<c:url var="iconBase" value="/images"/>
<body style="cursor:default" background="<c:url value="/images/body_white.gif"/>" leftmargin="0" topmargin="0"
      marginwidth="0" marginheight="0">
<%--Setup toolbar container--%>
<div id="toolBarObj"></div>
<%-- End toolbar container--%>
<table class="infotableborder" width="100%" border="0" cellspacing="0" cellpadding="0">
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
                            <li>&nbsp;&nbsp;Location: ${location.locationName}</li>
                            <li>&nbsp;&nbsp;Registration Date: ${registrationDate}</li>
                            <hr/>
                            <li>&nbsp;&nbsp;<a onclick="launchDHXWindow(450, 390, '<c:url
                                    value="EditFarmer.jsp"/>', 0, 'Edit User');"
                                               title="Edit/view the personal information for this farmer.">Edit
                                User Information</a></li>

                        </ul>
                    </td>
                    <td>
                        <ul>
                            <b>Personal Photo:</b>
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
<br>
</body>
<script type="text/javascript">


    var dhxWins,dhtmlxWin;

    function setupToolBar(toolbar) {

        toolbar.setIconsPath("<c:url value="/images/icons/"/>");
        toolbar.addButton('btnRegister', 0, "Open Agrofin Account", "credit_card-add.png", "credit_card-add-disabled.png");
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

    function launchDHXWindow(w, h, srcURL, resizable, title) {

        dhxWins = new dhtmlXWindows();
        dhtmlxWin = dhxWins.createWindow("launchWinDialog", 0, 0, w, h);
        dhtmlxWin.attachURL(srcURL);
        dhtmlxWin.setText(title);
        dhtmlxWin.button("park").hide();
        dhtmlxWin.centerOnScreen();
        if (resizable)
            dhtmlxWin.allowResize();
        else
            dhtmlxWin.denyResize();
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
            registerBankAccount()
        } else if (buttonId === 'btnCancel') {
            parent.closeWindow();
        }
    }

    function registerBankAccount() {
        var url = '<c:url value="../empower-account/ActionCreateFarmerMPowerAccount.jsp?farmerId=${farmerId}"/>';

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
    }

    var toolbar = new dhtmlXToolbarObject("toolBarObj");
    setupToolBar(toolbar);

</script>
</html>
