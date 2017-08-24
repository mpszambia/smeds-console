<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.views.*" %>
<%@ page import="com.ads.agropay.persistence.views.enums.OrganizationType" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Set" %>
<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%
    Scheme scheme = (Scheme) session.getAttribute(Scheme.class.getName());
    System.out.println("scheme.toXML() = " + scheme.toXML());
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
            if (organization.getOrganizationType() == OrganizationType.BANK) {
                banks.add((Bank) organization);
            } else if (organization.getOrganizationType() == OrganizationType.AIS) {
                suppliers.add((AgroInputSupplier) organization);
            }  else if (organization.getOrganizationType() == OrganizationType.COMMODITY_TRADER) {
                traders.add((CommodityTrader) organization);
            } else if (organization.getOrganizationType() == OrganizationType.AGRO_DEALER) {
                agroDealers.add((AgroDealer) organization);
            }
        }
    }

    pageContext.setAttribute("banks", banks);
    pageContext.setAttribute("suppliers", suppliers);
    pageContext.setAttribute("traders", traders);
    pageContext.setAttribute("agroDealers", agroDealers);
    pageContext.setAttribute("schemeOwner", schemeOwner);
    pageContext.setAttribute("farmers", scheme.getSchemeFarmers().size());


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

    <script type="text/javascript">

        var dhxTabbar,applicationLayout, dhtmlxWin, dhxWins,dhxSatelliteDataGridView,dhxBranchesDataGridView, dhxLayout;
        var satelliteRecordsPerPage = 200;
        var satellitePagesToDisplay = 10;

        var branchRecordsPerPage = 200;
        var branchPagesToDisplay = 10;

        function doOnLoad() {
        }


        function refreshParentGrid() {
            displayLocationFSPGrid(${param.locationId})
        }


        function createNewLocation(agroDealerId){
            if(agroDealerId>0){
                //save this field
                var submitUrl = "<c:url value="../actions/actionCreateRetailOutlet.jsp"/>?agroDealerId=${param.agroDealerId}";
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
                                reloadMe(agroDealerId);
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
                    var submitUrl = "<c:url value="../actions/actionUpdateAgroDealerAttribute.jsp"/>?agroDealerId=${param.agroDealerId}&fieldName="+fieldName+"&fieldValue=" + fieldValue;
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
<body onload="doOnLoad();" style="cursor:default; background-color:#e6f5fb;"  background="<c:url value="/images/body_white.gif"/>" marginwidth="0" marginheight="0">
<input type="hidden" id="tempField" name="tempField" value="0"/>
<table class="infotableborder" width="100%" border="0" cellspacing="0" cellpadding="0">
    <tr>
        <td>
            <table class="infotableborder" width="100%" border="0" cellspacing="0" cellpadding="0">
                <tr>
                    <td>
                        <table class="infotable" width="100%" border="0" cellspacing="0" cellpadding="2">
                            <tr>
                                <td valign="top" width="40"><img src="<c:url value="/images/icons/biginfo.gif"/>" width="30"
                                                                 height="22"></td>
                                <td colspan="5" width="100%"><b>${scheme.schemeName} details.</b></td>
                            </tr>
                            <tr>
                                <td>&nbsp;</td>
                                <td valign="top" colspan="5" >
                                    <ul>
                                        <li><b>Scheme Owner:</b> ${schemeOwner.organizationName}</li>
                                        <li>Scheme Code: ${scheme.schemeCode}</li>
                                        <li>Scheme Business Linkages: ${businessLinkCount} Organizations</li>
                                    </ul>
                                </td>
                                <td>&nbsp;</td>
                            </tr>
                            <tr>
                                <td>&nbsp;</td>
                                <td valign="top" >
                                    <b>Scheme Participants:</b>
                                    <BR>
                                    <b>Banks:</b>
                                    <ul>
                                        <c:forEach items="${banks}" var="bank">
                                            <li>${bank.organizationName}</li>
                                        </c:forEach>
                                    </ul>
                                </td>
                                <td valign="top" >
                                    <BR>
                                    <b>Input Suppliers:</b>
                                    <ul>
                                        <c:forEach items="${suppliers}" var="supplier">
                                            <li>${supplier.organizationName}</li>
                                        </c:forEach>
                                    </ul>
                                </td>
                                <td valign="top" >
                                    <BR>
                                    <b>Traders:</b>
                                    <ul>
                                        <c:forEach items="${traders}" var="trader">
                                            <li>${trader.organizationName}</li>
                                        </c:forEach>
                                    </ul>
                                </td>
                                <td valign="top" >
                                    <BR>
                                    <b>Agro-dealers:</b>
                                    <ul>
                                        <c:forEach items="${agroDealers}" var="agroDealer">
                                            <li>${agroDealer.organizationName}</li>
                                        </c:forEach>
                                    </ul>
                                </td>
                                <td valign="top" >
                                    <BR>
                                    <b>Farmers:</b>
                                    <ul>
                                        <li>${farmers} registered farmers</li>
                                    </ul>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
            </table>
        </td>
    </tr>
</table>
</body>
