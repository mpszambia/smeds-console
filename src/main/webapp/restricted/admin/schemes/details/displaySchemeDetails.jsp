<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.views.*" %>
<%@ page import="com.ads.agropay.persistence.views.enums.OrganizationType" %>
<%@ page import="com.ads.agropay.persistence.views.enums.SchemeFarmerVisibility" %>
<%@ page import="com.ads.agropay.persistence.views.enums.SchemeType" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.Arrays" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Set" %>
<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%
    Scheme scheme = (Scheme) session.getAttribute(Scheme.class.getName());
    Organization schemeOwner = ConsoleApplicationCore.getInstance().getOrganizationResource().getOrganizationById(scheme.getSchemeOwnerId()).getPayload();
    pageContext.setAttribute("scheme", scheme);
    pageContext.setAttribute("businessLinkCount", scheme.getSchemeParticipants().size());
    List<Bank> banks = new ArrayList<Bank>();
    List<AgroInputSupplier> suppliers = new ArrayList<AgroInputSupplier>();
    List<AgroDealer> agroDealers = new ArrayList<AgroDealer>();
    List<CommodityTrader> traders = new ArrayList<CommodityTrader>();
    Set<Organization> all = scheme.getSchemeParticipants();
    for (Organization organization : all) {
        if(organization!=null) {
            if (com.ads.agropay.persistence.views.enums.OrganizationType.resolve(organization.getOrganizationType()) == OrganizationType.BANK) {
                banks.add((Bank) organization);
            } else if (com.ads.agropay.persistence.views.enums.OrganizationType.resolve(organization.getOrganizationType()) == OrganizationType.AIS) {
                suppliers.add((AgroInputSupplier) organization);
            }  else if (com.ads.agropay.persistence.views.enums.OrganizationType.resolve(organization.getOrganizationType()) == OrganizationType.COMMODITY_TRADER) {
                traders.add((CommodityTrader) organization);
            } else if (com.ads.agropay.persistence.views.enums.OrganizationType.resolve(organization.getOrganizationType()) == OrganizationType.AGRO_DEALER) {
                agroDealers.add((AgroDealer) organization);
            }
        }
    }

    List<SchemeFarmerVisibility> schemeFarmerVisibilities = Arrays.asList(SchemeFarmerVisibility.values());
    List<SchemeType> schemeTypes = Arrays.asList(SchemeType.values());

    pageContext.setAttribute("schemeTypes", schemeTypes);
    pageContext.setAttribute("schemeFarmerVisibilities", schemeFarmerVisibilities);
    pageContext.setAttribute("InputPurchase", SchemeType.INPUT_PURCHASE);
    pageContext.setAttribute("CommodityPurchase", SchemeType.COMMODITY_PURCHASE);
    pageContext.setAttribute("banks", banks);
    pageContext.setAttribute("suppliers", suppliers);
    pageContext.setAttribute("traders", traders);
    pageContext.setAttribute("agroDealers", agroDealers);
    pageContext.setAttribute("schemeOwner", schemeOwner);
    pageContext.setAttribute("active", scheme.isActive()?"Yes":"No");
    pageContext.setAttribute("farmers", scheme.getSchemeFarmerCount());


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

        #viz {
            width: 800px;
            height: 400px;
            border: 1px solid lightgray;
            font: 22pt Verdana;
        }

    </style>
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlx.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/windows/codebase/skins/dhtmlxwindows_dhx_skyblue.css"/>">

    <script src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.js"/>"></script>
    <script src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>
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

    <script src="http://maps.googleapis.com/maps/api/js"></script>
    <%-- Neo4j Visualization - Disabled (requires Neo4j database running on localhost:7687)
    <script src="https://cdn.neo4jlabs.com/neovis.js/v1.4.0/neovis.js"></script>
    --%>
    <script type="text/javascript">

        var dhxTabbar,applicationLayout, dhtmlxWin, dhxWins,dhxSatelliteDataGridView,dhxBranchesDataGridView, dhxLayout;
        var satelliteRecordsPerPage = 200;
        var satellitePagesToDisplay = 10;

        var branchRecordsPerPage = 200;
        var branchPagesToDisplay = 10;

        function refreshParentGrid() {
            displayLocationFSPGrid(${param.locationId})
        }

        function reloadMe(agroDealerId){
            parent.displayDealerDetails(agroDealerId);
        }

        function saveFieldValue(field){
            var fieldValue = field.value;
            var fieldName = field.id;
            if(fieldValue.length>0){
                disableFieldEditing(field);
                if(ifFieldValueChanged(field,"tempField")){
                    //moduleProgressOn();
                    //save this field
                    var submitUrl = "<c:url value="../actions/actionUpdateSchemeAttribute.jsp"/>?fieldName="+fieldName+"&fieldValue=" + fieldValue;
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
                                if (code === '0') {
                                    //update successful, refresh satellite grid
                                    field.style.display = "none";
                                    updateHtmlField(field,newValue,"Html");
                                    parent.refreshSchemeGrid();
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

        function moduleProgressOn() {
            //parent is sub_confirmations.jsp
            parent.moduleProgressOn();
        }

        function moduleProgressOff() {
            //parent is sub_confirmations.jsp
            parent.moduleProgressOff();
        }

        /* Neo4j Visualization - Disabled (requires Neo4j database running on localhost:7687)
        var viz;
        function draw() {
            var config = {
                container_id: "viz",
                server_url: "bolt://localhost:7687",
                server_user: "neo4j",
                server_password: "123456",
                labels: {
                    "CONTRACT": {
                        "caption": "contractNumber",
                        "size": "contractId",
                        "schemeType": "contractType",
                        "title_properties": [
                            "contractNumber",
                            "contractType"
                        ]
                    }
                },
                initial_cypher: "MATCH (n:CONTRACT) RETURN n LIMIT 25"
            };

            viz = new NeoVis.default(config);
            viz.render();
        }
        */


    </script>

</head>
<c:url var="iconBase" value="/images"/>
<body style="cursor:default; background-color:#e6f5fb;"  background="<c:url value="/images/body_white.gif"/>" marginwidth="0" marginheight="0">
<input type="hidden" id="tempField" name="tempField" value="0"/>
<table class="infotableborder" width="100%" border="0" cellspacing="0" cellpadding="0">
    <tr>
        <td>
            <table class="infotableborder" width="100%" border="0" cellspacing="0" cellpadding="0">
                <tr>
                    <td>
                        <table class="infotable" width="100%" border="0" cellspacing="0" cellpadding="2">
                            <tr>
                                <td valign="top" width="40">
                        <c:if test="${not empty param.moduleIcon}">
                            <img src="<c:url value="/images/modIcons/${param.moduleIcon}"/>" width="32" height="32">
                        </c:if>
                    </td>
                                <td colspan="5" width="100%"><b>${scheme.schemeName} details.</b></td>
                            </tr>
                            <tr>
                                <td style="width: 20px;"></td>
                                <td valign="top">
                                    <b>Owner:</b>
                                </td>
                                <td colspan="2">${schemeOwner.organizationName}</td>
                            </tr>
                            <tr>
                                <td style="width: 20px;"></td>
                                <td valign="top">
                                    <b>Linkages:</b>
                                </td>
                                <td colspan="2">${businessLinkCount} Businesses</td>
                            </tr>

                            <tr>
                                <td style="width: 20px;"></td>
                                <td><b>Scheme Type:</b></td>
                                <td colspan="2" >${scheme.schemeType.readableValue}</td>
                            </tr>
                            <c:choose>
                                <c:when test="${scheme.schemeType == InputPurchase}">
                                    <tr>
                                        <td style="width: 20px;"></td>
                                        <td valign="top">
                                            <b>Funds Allocation:</b>
                                        </td>
                                        <td colspan="2"><fmt:formatNumber type="currency" minFractionDigits="2"  value="${scheme.creditAmount}"  currencySymbol="K" /></td>
                                    </tr>
                                </c:when>
                                <c:when test="${scheme.schemeType == CommodityPurchase }">
                                    <tr>
                                        <td style="width: 20px;"></td>
                                        <td valign="top">
                                            <b>Commodity Selection:</b>
                                        </td>
                                        <td colspan="2">
                                            <select style="display: none;"
                                                    onblur="saveFieldValue(this);"
                                                    style="width:100px"
                                                    id="schemeCommodity"
                                                    name="schemeCommodity"
                                                    size="1">
                                                <option value="">Select Commodity</option>
                                                <c:forEach items="${schemeFarmerVisibilities}" var="visibility">
                                                    <option value="${visibility.type}">${visibility.readableValue}</option>
                                                </c:forEach>
                                            </select>
                                        </td>
                                    </tr>
                                </c:when>
                            </c:choose>
                            <tr>
                                <td style="width: 20px;"></td>
                                <td><a style="cursor:hand;" onclick="enableFieldEditing('schemeFarmerVisibility')"
                                       title="Click here to edit the farmer visibility">Farmer Visibility:</a></td>
                                <td id="schemeFarmerVisibilityHtml">${scheme.schemeFarmerVisibility.readableValue}</td>
                                <td>
                                    <select style="display: none;"
                                            onblur="saveFieldValue(this);"
                                            style="width:100px"
                                            id="schemeFarmerVisibility"
                                            name="schemeFarmerVisibility"
                                            size="1">
                                        <option value="">Select Visibility</option>
                                        <c:forEach items="${schemeFarmerVisibilities}" var="visibility">
                                            <option value="${visibility.type}">${visibility.readableValue}</option>
                                        </c:forEach>
                                    </select>
                                </td>
                            </tr>

                            <tr>
                                <td style="width: 20px;"></td>
                                <td><a style="cursor:hand;" onclick="enableFieldEditing('schemeStatus')"
                                       title="Click here to edit the scheme status ">Active:</a></td>
                                <td id="schemeStatusHtml">${active}</td>
                                <td>
                                    <select style="display: none;"
                                            onblur="saveFieldValue(this);"
                                            style="width:100px"
                                            id="schemeStatus"
                                            name="schemeStatus"
                                            size="1">
                                        <c:choose>
                                            <c:when test="${scheme.active}">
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
                            </tr>
                            <tr>
                                <td colspan="6">
                                    <hr>
                                </td>

                            </tr>

                        </table>
                    </td>
                </tr>
            </table>
        </td>
    </tr>
</table>
<%-- Neo4j Visualization Container - Disabled
<div  id="viz"></div>
--%>
</body>
