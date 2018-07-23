<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.views.Input" %>
<%@ page import="com.ads.agropay.persistence.views.Scheme" %>
<%@ page import="com.ads.agropay.persistence.views.enums.SchemeType" %>
<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jstl/fmt_rt" %>
<%
    Long productId = Long.valueOf(request.getParameter("productId"));
    Input input = ConsoleApplicationCore.getInstance().getInputsResource().getById(productId).getPayload();
    Scheme scheme = (Scheme) session.getAttribute(Scheme.class.getName());
    SchemeType outGrowerScheme = SchemeType.OUT_GROWER;
    pageContext.setAttribute("scheme", scheme);
    pageContext.setAttribute("input", input);
    pageContext.setAttribute("outGrowerScheme", outGrowerScheme);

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
                    <td colspan="2"><b>${input.inputName} Details.</b></td>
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
                            <li>&nbsp;&nbsp;Product Type: ${input.inputType.typeName}</li>
                            <li>&nbsp;&nbsp;Description: ${input.inputName}</li>
                            <li>&nbsp;&nbsp;Vendor/Supplier: ${input.agroInputSupplier.organizationName}</li>
                        </ul>
                    </td>
                </tr>
                <c:if test="${scheme.schemeType == outGrowerScheme}">
                    <tr>
                        <td>
                            Select Allocation:
                        </td>
                        <td>
                            <select name="allocation" id="allocation">
                                <option selected value="1">1 unit per farmer</option>
                                <option value="2">2 units per farmer</option>
                                <option value="3">3 units per farmer</option>
                                <option value="4">4 units per farmer</option>
                                <option value="5">5 units per farmer</option>
                                <option value="6">6 units per farmer</option>
                                <option value="7">7 units per farmer</option>
                                <option value="8">8 units per farmer</option>
                                <option value="9">9 units per farmer</option>
                                <option value="9">10 units per farmer</option>
                            </select>

                        </td>
                    </tr>
                </c:if>
                <tr>
                    <td width="25%">
                        Unit Cost:
                    </td>
                    <td align="left">
                        <fmt:formatNumber type="currency" currencySymbol="K" groupingUsed="#,##.##"
                                          value="${input.unitPrice}"/>
                    </td>
                </tr>
                <tr>
                    <td width="25%">
                        Enter Scheme Cost:
                    </td>
                    <td align="left">
                        K&nbsp;<input class="textfield_effect" type="text" name="schemeCost" id="schemeCost">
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
        toolbar.addButton('btnRegister', 2, "Register", "credit_card-add.png", "credit_card-add-disabled.png");
        toolbar.setItemToolTip('btnRegister', 'Register on ${param.schemeName}');
        toolbar.addSeparator("sep", 3);
        toolbar.addButton('btnCancel', 4, "Cancel", "button_close.gif", "button_close.gif");
        toolbar.setItemToolTip('btnCancel', 'Cancel search');
        toolbar.addSeparator("sep", 5);
        toolbar.attachEvent("onClick", onButtonClick);

    }

    function onButtonClick(buttonId) {
        if (buttonId == 'btnSearch') {

        } else if (buttonId == 'btnRegister') {
            registerInputOnScheme()
        } else if (buttonId == 'btnCancel') {
            parent.closeWindow();
        }
    }

    function registerInputOnScheme() {
        var allocation = 0;
        <c:if test="${scheme.schemeType == outGrowerScheme}">
        var allocationField = document.getElementById("allocation");
        allocation = allocationField.options[allocationField.selectedIndex].value;
        </c:if>
        var schemeCost = document.getElementById("schemeCost").value;
        var url = '<c:url value="../actions/actionRegisterProductOnScheme.jsp?contractId=${param.contractId}&productId=${param.productId}&allocation="/>' + allocation + '&schemeCost=' + schemeCost;
        var ajaxRequest = GetBrowserXMLHttpRequest();
        // Create a function that will receive data sent from the server
        ajaxRequest.onreadystatechange = function () {
            if (ajaxRequest.readyState == 4) {
                var response = ajaxRequest.responseText;
                response = response.trimAll();
                var resultList = response.split('|');
                parent.moduleProgressOff();
                /* parent.refreshGrids();
                 parent.setupSchemeInputsGrid(true);*/
                if (resultList.length > 1) {
                    var code = resultList[0];
                    if (code == 0) {

                    } else {
                        alert(resultList[1]);
                    }
                }

                parent.reloadSchemeView();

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
