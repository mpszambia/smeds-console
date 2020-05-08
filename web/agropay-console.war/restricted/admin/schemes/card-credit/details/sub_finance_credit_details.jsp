<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.FinancialProductResource" %>
<%@ page import="com.ads.agropay.persistence.views.FinancialProduct" %>
<%@ page import="com.ads.agropay.persistence.views.Scheme" %>
<%@ page import="com.ads.agropay.persistence.views.SchemeCredit" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.List" %>
<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<%
    SimpleDateFormat sdf = new SimpleDateFormat("dd MMM, yyyy");
    List<FinancialProduct> products = new ArrayList<>();
    List<SchemeCredit> schemeCredits = new ArrayList<>();
    FinancialProduct currentProduct = new FinancialProduct();
    Scheme scheme  = (Scheme) session.getAttribute(Scheme.class.getName());
    schemeCredits = scheme.getSchemeCreditProducts();
    FinancialProductResource financialProductResource =  ConsoleApplicationCore.getInstance().getFinancialProductResource();
    boolean currentProductSet = false;
    if(schemeCredits!=null && schemeCredits.size()>0){
        for (SchemeCredit schemeCredit : schemeCredits) {
            products.add(schemeCredit.getFinancialProduct());
        }
        currentProductSet = true;
    }

    pageContext.setAttribute("currentProductSet", currentProductSet);
    pageContext.setAttribute("products", products);
    pageContext.setAttribute("widgetWidth", 100);
    pageContext.setAttribute("products", products);
    pageContext.setAttribute("currentProduct", currentProduct);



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
    <script type="text/javascript">

        var dhxTabbar,applicationLayout, dhtmlxWin, dhxWins,dhxSatelliteDataGridView,dhxBranchesDataGridView, dhxLayout;
        var satelliteRecordsPerPage = 200;
        var satellitePagesToDisplay = 10;

        var branchRecordsPerPage = 200;
        var branchPagesToDisplay = 10;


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
                    var submitUrl = "<c:url value="../actions/actionUpdateCreditProduct.jsp"/>?productId=" + fieldValue;
                    var ajaxRequest = GetBrowserXMLHttpRequest();
                    // Create a function that will receive data sent from the server
                    ajaxRequest.onreadystatechange = function () {
                        if (ajaxRequest.readyState === 4) {
                            var response = ajaxRequest.responseText;
                            response = response.trim();
                            var resultList = response.split('|');
                            if (resultList.length > 1) {
                                var code = resultList[0];

                                var newValue = resultList[1];
                                if (code === 0) {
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
            toolbar.addButton('btnRegister', 0, "Open Agrofin Account", "credit_card-add.png", "credit_card-add-disabled.png");
            toolbar.setItemToolTip('btnRegister', 'Open an MPower account');
            toolbar.addSeparator("sep", 1);
            toolbar.disableItem("btnRegister");
            toolbar.addButton('btnCancel', 2, "Cancel", "button_close.gif", "button_close.gif");
            toolbar.setItemToolTip('btnCancel', 'Cancel search');
            toolbar.addSeparator("sep", 3);
            toolbar.attachEvent("onClick", onButtonClick);
            <%
                if(!currentProductSet){
            %>
            toolbar.enableItem("btnRegister");
            <%
             }
            %>

        }

        function onButtonClick(buttonId) {
            if (buttonId === 'btnSearch') {

            }else if (buttonId === 'btnRegister') {
                registerBankAccount()
            } else if (buttonId === 'btnCancel') {
                parent.closeWindow();
            }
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
<c:choose>
    <c:when test="${currentProductSet}">
        <table class="infotableborder" width="100%" border="0" cellspacing="0" cellpadding="0">
            <tr>
                <td>
                    <table class="infotable" width="100%" border="0" cellspacing="0" cellpadding="2">
                        <tr>
                            <td align="left" id="MessageBoard" valign="top" colspan="4"></td>
                        </tr>
                        <tr>
                            <td  width="100%" colspan="4"><b>${currentProduct.productName} Details</b></td>
                        </tr>
                        <tr>
                            <td style="width: 20%;">
                                <a style="cursor:hand;"
                                   onclick="enableFieldEditing('organizationName')"
                                   title="Click here to edit the organization name">Product Name:</a></td>
                            <td valign="top" id="organizationNameHtml">${currentProduct.productName}</td>
                            <td >
                                <input style="display: none;"
                                       onblur="saveFieldValue(this);"
                                       onkeypress="saveFieldOnEnter(event);"
                                       class="textfield_effect"
                                       onfocus="highlight(event);"
                                       type="text"
                                       name="organizationName"
                                       id="organizationName"
                                       value="${currentProduct.productName}" maxlength="50">
                            </td>
                            <td style="width:20px;"></td>
                        </tr>
                        <tr style="vertical-align: top;">

                            <td style="width: 40%; vertical-align: top;">
                                <a style="cursor:hand;"
                                   onclick="enableFieldEditing('organizationDescription')"
                                   title="Click here to edit the organization name">Description:</a></td>
                            <td valign="top" id="organizationDescriptionHtml">${currentProduct.productShortName}</td>
                            <td>
                                <input style="display: none;"
                                       onblur="saveFieldValue(this);"
                                       onkeypress="saveFieldOnEnter(event);"
                                       class="textfield_effect"
                                       onfocus="highlight(event);"
                                       type="text"
                                       name="organizationDescription"
                                       id="organizationDescription"
                                       value="${currentProduct.productShortName}" maxlength="50">
                            </td>
                            <td style="width:20px;"></td>
                        </tr>
                        <tr style="vertical-align: top;">

                            <td style="width: 40%;vertical-align: top;" ><label for="organizationCode">
                                <a style="cursor:hand;" onclick="enableFieldEditing('organizationCode')"
                                   title="Click here to edit the organization code">Interest Rate:</a></label></td>
                            <td id="organizationCodeHtml">${currentProduct.interestRate}</td>
                            <td>
                                <input style="display: none;"
                                       onblur="saveFieldValue(this);"
                                       onkeypress="saveFieldOnEnter(event);"
                                       onfocus="highlight(event);"
                                       type="text"
                                       name="organizationCode"
                                       id="organizationCode"
                                       value="${currentProduct.interestRate}" maxlength="50">
                            </td>
                            <td style="width: 20px;"></td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
    </c:when>
    <c:otherwise>
        <table class="infotableborder" width="100%" border="0" cellspacing="0" cellpadding="0">
            <tr>
                <td>
                    <table class="infotable" width="100%" border="0" cellspacing="0" cellpadding="2">
                        <tr>
                            <td  width="100%" colspan="4"><b>Select a financial product to associate with this scheme:</b></td>
                        </tr>
                        <tr style="vertical-align: top;">
                            <td style="width: 40%; vertical-align: top;">
                                <a style="cursor:hand;"
                                   onclick="enableFieldEditing('schemeProduct')"
                                   title="Click here to select the scheme credit product">Scheme Credit Product:</a></td>
                            <td id="schemeProductHtml">None</td>
                            <td>
                                <select style="display: none; vertical-align: top;"
                                        onblur="saveFieldValue(this);"
                                        onkeypress="saveFieldOnEnter(event);"
                                        name="schemeProduct"
                                        id="schemeProduct">
                                    <option value="-1">Select Product</option>
                                    <c:forEach items="${products}" var="product">
                                        <c:set var="selected" value=""/>
                                        <c:if test="${product.productId==currentProduct.productId}">
                                            <c:set var="selected" value="SELECTED"/>
                                        </c:if>
                                        <option value="${product.productId}" ${selected}>${product.productName}</option>
                                    </c:forEach>
                                </select>
                            </td>
                            <td style="width: 20px;"></td>

                        </tr>
                    </table>
                </td>
            </tr>
        </table>
    </c:otherwise>

</c:choose>


<script type="text/javascript">
    /*var toolbar = new dhtmlXToolbarObject("toolBarObj");
    setupToolBar(toolbar);*/
</script>
</body>
