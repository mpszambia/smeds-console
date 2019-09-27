<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.BeneficiaryCardResource" %>
<%@ page import="com.ads.agropay.persistence.views.BeneficiaryCard" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jstl/fmt_rt" %>
<%
    String compoundCardId = request.getParameter("cardId");
    String[] values = compoundCardId.split("@");
    Long cardId = Long.valueOf(values[0]);
    Boolean issued = Boolean.valueOf(values[1]);
    BeneficiaryCardResource beneficiaryCardResource = ConsoleApplicationCore.getInstance().getBeneficiaryCardResource();
    RestResponse<BeneficiaryCard> beneficiaryCardRestResponse = beneficiaryCardResource.getById(cardId);
    BeneficiaryCard beneficiaryCard = null;
    if(beneficiaryCardRestResponse.isSuccess()){
        beneficiaryCard = beneficiaryCardRestResponse.getPayload();
        pageContext.setAttribute("beneficiaryCard",beneficiaryCard);
    }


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
                    <td colspan="2"><b>${beneficiaryCard.cardNumber} Details.</b></td>
                </tr>
                <tr>
                    <td align="left" id="MessageBoard" valign="top" colspan="2"></td>
                </tr>
                <tr>
                    <td valign="top" colspan="2">
                        <BR>
                        <ul>
                            <b>Details: </b>
                            <hr/>
                            <li>&nbsp;&nbsp;Card Number: ${beneficiaryCard.cardNumber}</li>
                            <li>&nbsp;&nbsp;Card Description: ${beneficiaryCard.storageType.cardDescription}</li>
                            <li>&nbsp;&nbsp;Storage Type: ${beneficiaryCard.storageType.readableValue}</li>
                            <li>&nbsp;&nbsp;Created On: <fmt:formatDate value="${beneficiaryCard.creationTime}"/></li>
                        </ul>
                    </td>
                </tr>
            </table>
        </td>
    </tr>

</table>
<br>
</body>
<script type="text/javascript">


    function setupToolBar(toolbar) {

        toolbar.setIconsPath("<c:url value="/images/icons/"/>");
        toolbar.addButton('btnCardCredit', 2, "Credit", "money2.png", "money2.png");
        toolbar.setItemToolTip('btnCardCredit', 'Credit card ${beneficiaryCard.cardNumber}');
        toolbar.addSeparator("sep", 3);
        toolbar.addButton('btnCancel', 4, "Cancel", "button_close.gif", "button_close.gif");
        toolbar.setItemToolTip('btnCancel', 'Cancel search');
        toolbar.addSeparator("sep", 5);
        toolbar.attachEvent("onClick", onButtonClick);

    }

    function onButtonClick(buttonId) {
        if (buttonId === 'btnSearch') {

        }else if (buttonId === 'btnCardCredit') {
            creditBeneficiaryCard()
        } else if (buttonId === 'btnCancel') {
            parent.closeWindow();
        }
    }

    function creditBeneficiaryCard(){
        var allocationField = document.getElementById("allocation");
        var schemeCost = document.getElementById("schemeCost").value;
        var allocation = allocationField.options[allocationField.selectedIndex].value;
        var url = '<c:url value="actions/actionRegisterProductOnScheme.jsp?schemeId=${param.schemeId}&productId=${param.productId}&allocation="/>'+allocation+'&schemeCost='+schemeCost;
        var ajaxRequest = GetBrowserXMLHttpRequest();
        // Create a function that will receive data sent from the server
        ajaxRequest.onreadystatechange = function () {
            if (ajaxRequest.readyState === 4) {
                var response = ajaxRequest.responseText;
                response = response.trim();
                var resultList = response.split('|');
                parent.moduleProgressOff();
                parent.refreshGrids();
                parent.setupSchemeInputsGrid(true);
                if (resultList.length > 1) {
                    var code = resultList[0];
                    if(code==='0') {

                    }else{
                        alert(resultList[1]);
                    }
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
