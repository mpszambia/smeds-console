<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 22, 2010
  Time: 3:10:12 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>


<html>
<head><title>Simple jsp page</title></head>

<link rel="shortcut icon" href="<c:url value="/images/icons/favicon.ico"/>">
<link rel="icon" type="image/gif" href="<c:url value="/images/icons/favicon.ico"/>">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlx.css"/> ">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.css"/>">
<script src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/layout/codebase/skins/dhtmlxlayout_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.css"/>">
<script src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
<script src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
<script src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.js"/>"></script>
<script src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
<script src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>
<script src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_blue.css"/>"/>
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/datagrid/codebase/skins/dhtmlxgrid_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn_bricks.css"/>">

<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlxTabbar/codebase/dhtmlxtabbar.css"/>">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlxDataView/codebase/dhtmlxdataview.css"/>">
<script src="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlxTabbar/codebase/dhtmlxtabbar.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlxTabbar/codebase/dhtmlxtabbar_start.js"/>"></script>

<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgridcell.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_start.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlxDataView/codebase/dhtmlxdataview.js"/>"></script>

<script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>

<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/tabbar/codebase/dhtmlxtabbar.css"/>"/>
<link rel="stylesheet" type="text/css" href="<c:url value="/css/applicationStyle.css"/>"/>

<script type="text/javascript">

    var dhxModuleLayout, dhxProductDetailsLayout,dhxProductCatalogLayout, dhxProductSalesGrid, dhxCatalogDataView, dhxInputsDataGridView;
    var dhxDetailsToolbar, dhxStoreStatusBar,dhxCatalogToolbar, dhxFilterToolbar;
    var dhxTabbar;
    var productDetails = "productDetails";
    var productCatalog = "productCatalog";
    var dhtmlxWin;
    var searchField;
    var filterText = "*";
    var stateMap;
    var retailersGridUrl = '<c:url value="sub_retailers_grid.jsp"/>';


    function setupLayout() {
        setupInnerLayout();
    }

    function remoteLoad(field) {
        searchField = field;
        setupLayout();
    }

    function closeWindow() {
        dhtmlxWin.close();
    }

    function setupInnerLayout() {
        dhxModuleLayout = new dhtmlXLayoutObject(document.body, "2E");
        setupTabbar();
        dhxModuleLayout.cells("b").setText("Product Sales")
        return true;
    }

    function setupTabbar() {
        try {
            dhxTabbar = dhxModuleLayout.cells("a").attachTabbar();
            dhxTabbar.addTab(productDetails, "Product Details", "130px");
            dhxTabbar.addTab(productCatalog, "Product Catalog", "130px");
            dhxTabbar.setImagePath("<c:url value="/dhtmlx/dhtmlxTabbar/codebase/imgs/"/>");
            dhxProductDetailsLayout = dhxTabbar.cells(productDetails).attachLayout("2U");
            setupDetailsContentPane();
            dhxProductCatalogLayout = dhxTabbar.cells(productCatalog).attachLayout("1C");
            setupCatalogContentPane();
            dhxTabbar.setTabActive(productCatalog);
            dhxTabbar.setTabActive(productDetails);
            //dhxTabbar.attachEvent("onSelect", setLastViewedInputTabCookie);
            //setLastViewedInputTab(dhxTabbar);
        }catch(err){
            alert(err.message);
        }
    }

    function setupDetailsContentPane(layout) {
        dhxDetailsToolbar = dhxProductDetailsLayout.cells("a").attachToolbar();
        setupDetailsToolBar(dhxDetailsToolbar);
        dhxProductDetailsLayout.cells("b").hideHeader();
        var width = screen.availWidth * 0.625;
        dhxProductDetailsLayout.cells("b").setWidth(width);
        setupInputProductsGrid();
        loadRetailersGrid();
        loadInputCatalogDataGrid(-1);

    }

    function setupCatalogContentPane(layout) {
        dhxCatalogToolbar = dhxProductCatalogLayout.cells("a").attachToolbar();
        setupCatalogToolBar(dhxCatalogToolbar);
        dhxProductCatalogLayout.cells("a").setText("Input Store");
        loadInputCatalogDataView();
        dhxStoreStatusBar =  dhxProductCatalogLayout.cells("a").attachStatusBar();

    }

    function loadNoContext() {
        dhxProductDetailsLayout.cells("c").attachURL("<c:url value="NoContext.jsp?moduleIcon=${param.moduleIcon}"/>");
    }

    function loadRetailersGrid() {
        searchField = (searchField != null) ? searchField : "";
        dhxProductDetailsLayout.cells("a").showHeader();
        dhxProductDetailsLayout.cells("a").setText("Retailers");
        var url = retailersGridUrl + "?searchField=" + searchField + "&filterText=" + filterText;
        dhxProductDetailsLayout.cells("a").attachURL(url);
    }

    var inputCatalogDataUrl = "<c:url value="./data/input_catalog_data_view_data.jsp"/>";
    function loadInputCatalogDataView() {
        if(dhxCatalogDataView){
            dhxCatalogDataView.clearAll();
        }else {
            dhxCatalogDataView = dhxProductCatalogLayout.cells("a").attachDataView({
                type: {
                    template: "<center>#ProductName#<br><br><img src='#Image#' alt='#Description#'><br>#Price#</center>",
                    margin: 5,
                    padding: 15,
                    height: 75,
                    width: 150
                },
                tooltip: {
                    template: "#Description#"
                }
            });
            dhxCatalogDataView.attachEvent("onItemClick",displayProductDetails);
            dhxCatalogDataView.attachEvent("onItemDblClick",uploadProductImage);
        }
        dhxCatalogDataView.load(inputCatalogDataUrl,formatCatalogItems);
    }

    function uploadProductImage(id, ev, html){
        alert('uploadProductImage');
    }

    function displayProductDetails(id, ev, html){
        displayInputCatalogDetails(id,null)
    }

    function displayProductSales(productId){

    }

    function setupProductSalesGrid(){
        dhxProductSalesGrid =  dhxProductCatalogLayout.cells("c").attachGrid();
    }

    function formatCatalogItems(){
        //alert("formatCatalogItems");
    }

    var dataUrl = '<c:url value="sub_inputs_grid_data.jsp"/>';
    function loadInputCatalogDataGrid(organizationId) {
        if (organizationId > 0 && dhxInputsDataGridView ) {
            searchField = (searchField != null) ? searchField : "";
            var url = dataUrl + "?organizationId=" + organizationId + "&searchField=" + searchField + "&filterText=" + filterText;
            dhxInputsDataGridView.clearAndLoad(dataUrl);
        }
    }


    function setupInputProductsGrid() {
        dhxProductDetailsLayout.cells("b").showHeader();
        dhxProductDetailsLayout.cells("b").setText("Registered Inputs");

        dhxInputsDataGridView = dhxProductDetailsLayout.cells("b").attachGrid();
        dhxInputsDataGridView.preventIECaching(true);
        dhxInputsDataGridView.setHeader("&nbsp;,Product,Retailer,Retail Price,Supplier, MSRP,Active");
        dhxInputsDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/"/>");
        dhxInputsDataGridView.setSkin("dhx_skyblue");
        dhxInputsDataGridView.setColTypes("img,ro,ro,ro,ro,ro,ch");
        dhxInputsDataGridView.setColSorting("na,str,str,str,str,str,str");
        dhxInputsDataGridView.setInitWidths("20,260,260,80,260,80,60");
        dhxInputsDataGridView.setColAlign("left,left,left,center,left,center,center");

        dhxInputsDataGridView.init();
        dhxInputsDataGridView.attachEvent("onCheck", updateInputCatalogEntry);
        dhxInputsDataGridView.attachEvent("onRowSelect", displayInputCatalogDetails);

    }



    function updateInputCatalogEntry(rowId, columnId, state) {
        var url = "<c:url value="./actions/actionUpdateInputCatalogActivation.jsp"/>?inputCatalogId="+rowId+"&state=" + state;
        var ajaxRequest = GetBrowserXMLHttpRequest();
        parent.moduleProgressOn();
        // Create a function that will receive data sent from the server
        ajaxRequest.onreadystatechange = function () {
            if (ajaxRequest.readyState === 4) {
                var response = ajaxRequest.responseText;
                response = response.trim();
                var resultList = response.split('|');
                if (resultList.length > 1) {
                    var code = resultList[0];
                    if (code === '0') {
                        //update successful, refresh satellite grid
                        parent.moduleProgressOff();
                        parent.loadInputCatalogDataGrid(${param.organizationId});
                    } else {
                        //not successful with update, notify user
                        alert(resultList[1]);
                    }
                }
            }
        };
        ajaxRequest.open("GET", url, true);
        ajaxRequest.send(null);
    }


    function dataLoadingStarted(grid_obj) {
        moduleProgressOn();
    }

    function dataLoadingEnded(grid_obj) {
        dhxDataGridView.groupBy(supplierColumn);
        moduleProgressOff();
    }


    function setupDetailsToolBar(toolbar) {

        toolbar.setIconsPath("<c:url value="/images/icons/" />");
        toolbar.setSkin('dhx_skyblue');
        toolbar.addButton('btnSearch', 1, "", "view.png", "view.png");
        toolbar.disableItem("btnSearch");


        toolbar.addInput("searchText", 4, "", 200);
        toolbar.setItemToolTip('btnSearch', 'Search for an input');
        toolbar.setItemToolTip('searchText', 'Type in search value and hit enter');
        toolbar.addSeparator("sep", 5);

        toolbar.addButton('btnAdd', 6, "Add", "packages-new.png", "packages-new.png");
        toolbar.setItemToolTip('btnAdd', 'Add an input into the catalog');
        toolbar.addSeparator("sep", 7);

        toolbar.addButton('btnRefresh', 8, "Refresh", "refresh.png", "refresh.png");
        toolbar.setItemToolTip('btnRefresh', 'Refresh the inbox');

        toolbar.addSeparator("sep3", 9);
        toolbar.addButton('btnClose', 10, "Close", "button_close.gif", "button_cancel.gif");
        toolbar.setItemToolTip('btnClose', 'Close');

        toolbar.attachEvent("onClick", onButtonClick);
        toolbar.attachEvent("onEnter", handleEnter);


        return true;
    }

    function setupCatalogToolBar(toolbar) {

        toolbar.setIconsPath("<c:url value="/images/icons/" />");
        toolbar.setSkin('dhx_skyblue');
        toolbar.addButton('btnSearch', 1, "", "view.png", "view.png");
        toolbar.disableItem("btnSearch");


        toolbar.addInput("searchText", 4, "", 200);
        toolbar.setItemToolTip('btnSearch', 'Search for an input');
        toolbar.setItemToolTip('searchText', 'Type in search value and hit enter');
        toolbar.addSeparator("sep", 5);

        toolbar.addButton('btnAdd', 6, "Add", "packages-new.png", "packages-new.png");
        toolbar.setItemToolTip('btnAdd', 'Add an input into the catalog');
        toolbar.addSeparator("sep", 7);

        toolbar.addButton('btnRefresh', 8, "Refresh", "refresh.png", "refresh.png");
        toolbar.setItemToolTip('btnRefresh', 'Refresh the inbox');

        toolbar.addSeparator("sep3", 9);
        toolbar.addButton('btnClose', 10, "Close", "button_close.gif", "button_cancel.gif");
        toolbar.setItemToolTip('btnClose', 'Close');

        toolbar.attachEvent("onClick", onButtonClick);
        toolbar.attachEvent("onEnter", handleEnter);


        return true;
    }

    /**
     *
     * @param itemId
     */
    function handleEnter(itemId) {
        if (itemId === 'searchText') {
            var searchValue = dhxDetailsToolbar.getValue(itemId);
            searchInputCatalog(searchValue);
        }
    }

    /**
     *
     * @param searchValue
     */
    function searchInputCatalog(searchValue) {
        searchValue = (searchValue != null) ? searchValue : "";


    }

    function onButtonClick(buttonId) {

        switch (buttonId) {

            case 'btnAdd' : {
                loadAddInputForm();
            }
                break;

            case 'btnRefresh' : {
                refresh();
            }
                break;

            case 'btnClose' : {
                loadNoContext();
            }
                break;
            default: {
                filterText = buttonId;
                var searchValue = dhxDetailsToolbar.getValue("searchText");
                searchInputCatalog(searchValue);
                setFilterMode(stateMap[buttonId]);
            }
                break;
        }
    }

    function refresh(){
        loadInputCatalogDataGrid(-1);
        loadNoContext();
    }


    function displayDistributorProducts(organizationId) {
        loadInputCatalogDataGrid(organizationId);
    }

    function displayInputCatalogDetails(inputCatalogId,cellInd) {
        dhxModuleLayout.cells("b").attachURL("<c:url value="displayInputCatalogProfile.jsp"/>?inputCatalogId=" + inputCatalogId);
    }

    function launchDHXProductEditWindow(w, h, resizable, title) {

        var srcURL = '<c:url value="details/editInputCatalogDialog.jsp"/>';
        dhtmlxWin = dhxModuleLayout.dhxWins.createWindow("launchWinDialog", 0, 0, w, h);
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


    function closeEditWindow(reload) {
        if (dhtmlxWin) {
            dhtmlxWin.close();
        }
        if (reload) {
            location.reload();
        }
    }

    function loadAddInputForm() {
        dhxProductDetailsLayout.cells("b").attachURL("<c:url value="registerInputCatalogForm.jsp"/>");
    }

    function setFilterMode(filterMode) {
        dhxDetailsToolbar.setItemText('btnLabel', "( " + filterMode + " )");
    }

    function moduleProgressOn() {
        dhxModuleLayout.progressOn();
    }

    function moduleProgressOff() {
        dhxModuleLayout.progressOff();
    }


    function childProgressOn() {
        dhxProductDetailsLayout.cells("b").progressOn();
    }

    function childProgressOff() {
        dhxProductDetailsLayout.cells("b").progressOff();

    }

    function reloadOrderGrid(params) {


    }

    function setLastViewedInputTabCookie(tabId,lastId){
        document.cookie = 'LastViewedInputTabCookie=' + tabId + '; expires=${cookieExpiry}; path=/';
        return true;
    }

    function setLastViewedInputTab(tabbar){
        //now let's see what the user was looking at last before we set the active
        var activeTab =  '${cookie.LastViewedInputTabCookie.value}';
        if(activeTab){
            if(activeTab.indexOf(productDetails)>-1){
                tabbar.setTabActive(productDetails);
            }else if(activeTab.indexOf(productCatalog)>-1){
                tabbar.setTabActive(productCatalog);
            }
        }else{
            tabbar.setTabActive(productCatalog);
        }
        return true;
    }


</script>

<body onload="setupLayout();"></body>
</html>