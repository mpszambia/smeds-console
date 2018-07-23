<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.Commodity" %>
<%@ page import="com.ads.agropay.persistence.views.Organization" %>
<%@ page import="com.ads.agropay.persistence.views.enums.OrganizationType" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.Collections" %>
<%@ page import="java.util.Date" %>
<%@ page import="java.util.List" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<html>
<head>
    <title></title>
    <style type="text/css">BODY {
        border: 0;
        margin: 0;
        cursor: default;
    }</style>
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

    <%
        User currentUser = (User) session.getAttribute(User.SessionAttributeName);


        List<OrganizationType> organizationTypes = new ArrayList<OrganizationType>();
        Collections.addAll(organizationTypes, OrganizationType.values());
        organizationTypes.remove(OrganizationType.UNKNOWN);
        pageContext.setAttribute("organizationTypes", organizationTypes);


        //Organization organization = ConsoleApplicationCore.getInstance().getOrganizationResource().getOrganizationById(currentUser.getOrganizationId()).getPayload();
        List<Organization> organizations = ConsoleApplicationCore.getInstance().getOrganizationResource().getAllOrganizationsOfType(OrganizationType.COMMODITY_TRADER.getType()).getPayload().getValues();
        List<Commodity> commodities = ConsoleApplicationCore.getInstance().getCommoditiesResource().getUncommittedCommoditiesForTrader(currentUser.getOrganizationId()).getPayload().getValues();
        pageContext.setAttribute("organizations", organizations);
        pageContext.setAttribute("commodities", commodities);
        pageContext.setAttribute("currentUser", currentUser);
        pageContext.setAttribute("time", (new Date()).getTime());

    %>

</head>
<body onload="refreshForm();">
<div id="form1" style="position:absolute; width:100%; height:90%; overflow:auto">
    <form method="POST" action="#" name="createInputForm" id="createInputForm" class="mpsform">
        <input type="hidden" name="createdBy" id="createdBy" value="${currentUser.userId}"/>
        <c:set var="iFrameSrc" value="/html/blank.html"/>
        <iframe name="codeframe" src="<c:url value="${iFrameSrc}" />"
                style="position: absolute; top: 0; left: 0; width: 0; height: 0; display:none"></iframe>
        <%--start form here--%>
        <%--place toolbar here--%>
        <div id="mainToolBarObj"></div>
        <div id="toolBarObj"></div>
        <table width="60%">
            <tr>
                <td width="33%" valign="top">
                    <%--this section is displayed if the vehicle already exists within the system--%>
                    <FIELDSET style="width:100%;height: 100%;  vertical-align:top">
                        <legend>Commodity Catalog Data Entry Form</legend>
                        <hr width="100%" size="1" style="color:green;" align="center">
                        <table>
                            <tr>
                                <td width="40%" align="right">
                                    <label for="organizationType">Organization Type:<em><font
                                            color="red">*</font></em></label>
                                </td>
                                <td width="40%">
                                    <select id="organizationType"
                                            name="organizationType"
                                            onchange="loadOrganizationsOfType(this.value);"
                                            size="1"
                                            tabindex="2">
                                        <option value="-1">-Select Type-</option>
                                        <c:forEach items="${organizationTypes}" var="data">
                                            <option value="${data.type}">${data.name}</option>
                                        </c:forEach>
                                    </select>
                                </td>
                            </tr>
                            <tr>
                                <td width="40%" align="right">
                                    <label for="commodityTrader">Commodity Provider:<em><font
                                            color="red">*</font></em></label>
                                </td>
                                <td align="left">
                                    <select tabindex="1"
                                            id="commodityTrader"
                                            name="commodityTrader"
                                            class="textfield_effect">
                                        <c:forEach items="${organizations}" var="trader">
                                            <option value="${trader.organizationId}">${trader.organizationName}</option>
                                        </c:forEach>
                                    </select>
                                </td>
                            </tr>
                            <tr>
                                <td width="40%" align="right">
                                    <label for="commodityType">Commodity Type:<em><font
                                            color="red">*</font></em></label>
                                </td>
                                <td align="left">
                                    <select tabindex="2"
                                            id="commodityType"
                                            name="commodityType"
                                            class="textfield_effect">
                                        <c:forEach items="${commodities}" var="commodity">
                                            <option value="${commodity.commodityId}">${commodity.commodityName}</option>
                                        </c:forEach>
                                    </select>
                                </td>
                            </tr>
                            <tr>
                                <td width="40%" align="right">
                                    <label for="catalogPrice">Catalog Price:<em><font
                                            color="red">*</font></em></label>
                                </td>
                                <td align="left">
                                    <input tabindex="3"
                                           size="10"
                                           class="textfield_effect"
                                           name="catalogPrice"
                                           id="catalogPrice"
                                           onkeyup="ensureNumeric(this);"
                                           onfocus="highlight(event);"
                                    />
                                </td>
                            </tr>

                        </table>
                    </FIELDSET>
                </td>
            </tr>
        </table>
    </form>
</div>

</body>
<script>


    function onButtonClick(buttonId) {
        if (buttonId == 'btnCancel') {
            parent.loadNoContext();
        } else if (buttonId == 'btnSave') {
            createCatalogEntry();
        }
    }

    function setupToolBar(toolbar) {

        toolbar.setIconsPath("<c:url value="/images/icons/" />");
        toolbar.addButton('btnSave', 0, "Save", "save.png", "save.png");
        toolbar.setItemToolTip('btnSave', 'Save new commodity catalog entry');
        toolbar.addSeparator("sep", 1);

        toolbar.addButton('btnCancel', 4, "Close", "button_cancel.gif", "button_cancel.gif");
        toolbar.setItemToolTip('btnCancel', 'Close this window');
        toolbar.attachEvent("onClick", onButtonClick);

        return true;
    }


    function initiateValidator() {
        frmValidator = new Validator("createInputForm");
        frmValidator.EnableMsgsTogether();
    }


    function loadOrganizationsOfType(organizationType) {

        var clientIdField = document.getElementById("commodityTrader");
        removeSelectionOptions(clientIdField);
        var submitUrl = "<c:url value="../../data/retrieveOrganizationsByType.jsp"/>?organizationType=" + organizationType;
        var ajaxRequest = GetBrowserXMLHttpRequest();
        // Create a function that will receive data sent from the server
        ajaxRequest.onreadystatechange = function () {
            if (ajaxRequest.readyState == 4) {
                var response = ajaxRequest.responseText;
                response = response.trimAll();
                var resultList = response.split('|');
                if (resultList.length > 1) {
                    var code = resultList[0];
                    var json = resultList[1];
                    if (code == 0) {
                        //update successful, refresh satellite grid
                        var organizations = JSON.parse(json);
                        var arr = [];
                        for (var x in organizations) {
                            arr.push(organizations[x]);
                        }
                        //now begin to populate the list
                        var opt = document.createElement('option');
                        opt.value = "";
                        opt.innerHTML = "-Select Client-";
                        clientIdField.appendChild(opt);
                        var arrayLength = arr.length;
                        for (var i = 0; i < arrayLength; i++) {
                            opt = document.createElement('option');
                            opt.value = arr[i].id;
                            opt.innerHTML = arr[i].name;
                            clientIdField.appendChild(opt);
                        }
                    } else {
                        //not successful with update, notify user
                    }
                }

            }
        };
        ajaxRequest.open("GET", submitUrl, true);
        ajaxRequest.send(null);

    }


    function createCatalogEntry() {
        var commodityType, commodityTrader, catalogPrice;

        catalogPrice = document.getElementById("catalogPrice").value;
        commodityType = document.getElementById("commodityType");
        commodityType = commodityType.options[commodityType.selectedIndex].value;
        commodityTrader = document.getElementById("commodityTrader");
        commodityTrader = commodityTrader.options[commodityTrader.selectedIndex].value;


        var urlParams = "?catalogPrice=" + catalogPrice + "&commodityType=" + commodityType + "&commodityType=" + commodityType + "&commodityTrader=" + commodityTrader;
        var url = '<c:url value="actions/actionRegisterCommodityInCatalog.jsp"/>' + urlParams;

        var ajaxRequest = GetBrowserXMLHttpRequest();
        // Create a function that will receive data sent from the server
        ajaxRequest.onreadystatechange = function () {
            if (ajaxRequest.readyState == 4) {
                parent.moduleProgressOff();
                var response = ajaxRequest.responseText;
                response = response.trimAll();
                var resultList = response.split('|');
                if (resultList.length > 1) {
                    var code = resultList[0];
                    if (code == 0) {
                        parent.refreshCommoditiesGrid();
                    } else {
                        alert(resultList[1]);
                    }
                    parent.loadRegisteredInputsGrid();
                    parent.loadNoContext();

                }
            }
        };
        parent.moduleProgressOn();
        ajaxRequest.open("GET", url, true);
        ajaxRequest.send(null);
    }


    var frmValidator;
    var toolbar = new dhtmlXToolbarObject("toolBarObj");
    setupToolBar(toolbar);
    document.createInputForm.commodityTrader.focus();


</script>
</html>