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
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_math.js"/>"></script>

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

    var dhxModuleLayout, dhxProductDetailsLayout,dhxProductCatalogLayout,dhxProductSalesLayout,dhxProductSalesBuyingPopulationGrid, dhxProductSalesGrid, dhxCatalogDataView, dhxInputsCatalogGridView;
    var dhxInputCatalogToolbar,dhxInputSalesFarmerToolbar,dhxInputSalesProductToolbar, dhxStoreStatusBar,dhxInputGridToolbar, dhxFilterToolbar;
    var dhxInputProductsTabbar;
    var selectedOrganizationId;
    var productDetails = "productDetails";
    var productCatalog = "productCatalog";
    var productSales = "productSales";
    var dhtmlxWin;
    var searchField;
    var filterText = "*";
    var stateMap;
    var dhxProductDistributorsGridView;


    function setupLayout() {
        setupInnerLayout();
    }

    function remoteLoad(field) {
        searchField = field;
        setupLayout();
    }

    function closeWindow() {
        if(loadAddInputWins) {
            loadAddInputWins.window("loadAddInputFormWinDialog").close();
        }
    }

    function setupInnerLayout() {
        dhxModuleLayout = new dhtmlXLayoutObject(document.body, "2E");
        setupTabbar();
        dhxModuleLayout.cells("b").setText("Product Details");
        return true;
    }

    function setupTabbar() {
        try {
            dhxInputProductsTabbar = dhxModuleLayout.cells("a").attachTabbar();
            dhxInputProductsTabbar.addTab(productDetails, "Product Details", "130px");
            dhxInputProductsTabbar.addTab(productCatalog, "Product Catalog", "130px");
            dhxInputProductsTabbar.addTab(productSales, "Product Sales", "130px");
            dhxInputProductsTabbar.setImagePath("<c:url value="/dhtmlx/dhtmlxTabbar/codebase/imgs/"/>");
            dhxProductDetailsLayout = dhxInputProductsTabbar.cells(productDetails).attachLayout("2U");
            setupDetailsContentPane();
            dhxProductCatalogLayout = dhxInputProductsTabbar.cells(productCatalog).attachLayout("1C");
            setupCatalogContentPane();
            dhxProductSalesLayout = dhxInputProductsTabbar.cells(productSales).attachLayout("2U");
            setupSalesContentPane();
            dhxInputProductsTabbar.setTabActive(productCatalog);
            dhxInputProductsTabbar.setTabActive(productDetails);
            dhxInputProductsTabbar.setTabActive(productSales);
            dhxInputProductsTabbar.attachEvent("onSelect", setLastViewedInputTabCookie);
            setLastViewedInputTab(dhxInputProductsTabbar);
        }catch(err){
            alert(err.message);
        }
    }

    function setupDetailsContentPane() {
        dhxInputGridToolbar = dhxProductDetailsLayout.cells("a").attachToolbar();
        setupInputGridToolBar();
        dhxProductDetailsLayout.cells("b").hideHeader();
        var width = screen.availWidth * 0.625;
        dhxProductDetailsLayout.cells("b").setWidth(width);
        setupInputProductsGrid();
        loadRetailersGrid();
        loadInputCatalogDataGrid(-1);

    }

    function setupCatalogContentPane() {
        dhxInputCatalogToolbar   = dhxProductCatalogLayout.cells("a").attachToolbar();
        setupInputCatalogToolBar();
        dhxProductCatalogLayout.cells("a").setText("Product Catalog");
        loadInputCatalogDataView();
        dhxStoreStatusBar =  dhxProductCatalogLayout.cells("a").attachStatusBar();

    }

    var buyingPopulationGridUrl = '<c:url value="purchasing/buying-population/buying_population_grid_data.jsp"/>';
    var farmerStoreUrl = "<c:url value="purchasing/buying-population/farmer_purchase.jsp?schemeId=-1"/>";
    function setupSalesContentPane() {
        try {
            dhxInputSalesFarmerToolbar = dhxProductSalesLayout.cells("a").attachToolbar();
            setupInputSalesFarmerToolBar();
            dhxInputSalesProductToolbar = dhxProductSalesLayout.cells("b").attachToolbar();
            setupInputSalesProductToolBar();
            dhxProductSalesLayout.cells("a").setText("Farmers");
            dhxProductSalesLayout.cells("b").setText("Catalog");
            dhxProductSalesBuyingPopulationGrid = dhxProductSalesLayout.cells("a").attachGrid();
            setupProductSalesBuyingPopulationGrid();

        }catch(err){
            alert(err.message);
        }
    }

    function setupProductSalesBuyingPopulationGrid(){

        dhxProductSalesBuyingPopulationGrid.preventIECaching(true);
        dhxProductSalesBuyingPopulationGrid.setHeader("&nbsp;,Name,Gender,NRC#,Location,Town, Registered,Mobile");
        dhxProductSalesBuyingPopulationGrid.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
        dhxProductSalesBuyingPopulationGrid.setSkin("dhx_skyblue");
        dhxProductSalesBuyingPopulationGrid.setColTypes("img,ro,ro,ro,ro,ro,ro,ro");
        dhxProductSalesBuyingPopulationGrid.setColSorting("na,str,str,str,str,str,date,int");
        dhxProductSalesBuyingPopulationGrid.setInitWidths("30,130,50,75,120,90,70,80");
        dhxProductSalesBuyingPopulationGrid.setColAlign("center,left,center,left,left,left,left,right");
        dhxProductSalesBuyingPopulationGrid.init();
        dhxProductSalesBuyingPopulationGrid.attachEvent("onRowSelect", displayProductCatalog);
    }

    function displayProductCatalog(rowId){
        var url = farmerStoreUrl+"&beneficiaryId="+rowId;
        var width = screen.availWidth*0.425;
        var height = screen.availHeight*0.575;
        launchDHXWindow(width,height,url,true,"Farmer Store Purchase");
    }

    var dhxWins;
    function launchDHXWindow(w, h, srcURL, resizable, title) {
        dhxWins = new dhtmlXWindows();
        dhtmlxWin = dhxWins.createWindow("launchWinDialog", 0, 0, w, h);
        dhtmlxWin.attachURL(srcURL);
        dhtmlxWin.setText(title);
        dhtmlxWin.centerOnScreen();
        if (resizable) {
            dhtmlxWin.allowResize();
        }else {
            dhtmlxWin.denyResize();
        }

    }

    function loadNoContext() {
        dhxProductDetailsLayout.cells("c").attachURL("<c:url value="NoContext.jsp?moduleIcon=${param.moduleIcon}"/>");
    }

    var filterOn;
    var displayRows = 20;
    var distributorsDataUrl = '<c:url value="sub_retailers_grid_data.jsp"/>?count=200';
    function loadRetailersGrid() {
        searchField = (searchField != null) ? searchField : "";
        if(dhxProductDistributorsGridView){
            dhxProductDistributorsGridView.clearAndLoad(distributorsDataUrl);
        }else {
            dhxProductDetailsLayout.cells("a").showHeader();
            dhxProductDetailsLayout.cells("a").setText("Retailers");
            dhxProductDistributorsGridView = dhxProductDetailsLayout.cells("a").attachGrid();
            dhxProductDistributorsGridView.preventIECaching(true);
            dhxProductDistributorsGridView.setHeader("&nbsp;,Retailer,Type, Products,Catalog Products");
            dhxProductDistributorsGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/"/>");
            dhxProductDistributorsGridView.setSkin("dhx_skyblue");
            dhxProductDistributorsGridView.setColTypes("img,ro,ro,ro,ro");
            dhxProductDistributorsGridView.setColSorting("na,str,str,str,str");
            dhxProductDistributorsGridView.setInitWidths("20,300,120,70,120");
            dhxProductDistributorsGridView.setColAlign("left,left,right,right,right");

            dhxProductDistributorsGridView.init();
            dhxProductDistributorsGridView.attachEvent("onRowSelect", displayDistributorProducts);
            //dhxProductDistributorsGridView.attachEvent("onCheck", updateSupplierCatalogEntry);
            dhxProductDistributorsGridView.attachEvent("onXLS", dataLoadingStarted);
            dhxProductDistributorsGridView.attachEvent("onXLE", dataLoadingEnded);

            dhxProductDistributorsGridView.loadXML(distributorsDataUrl);
        }
    }


    function updateSupplierCatalogEntry(distributorId, columnId, state) {
        var url = "<c:url value="./actions/actionUpdateDistributorCatalogActivation.jsp"/>?distributorId="+distributorId+"&state=" + state;
        var ajaxRequest = GetBrowserXMLHttpRequest();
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
                        parent.refresh();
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



    var inputCatalogDataUrl = "<c:url value="./data/input_catalog_data_view_data.jsp"/>";
    function loadInputCatalogDataView() {
        if(dhxCatalogDataView){
            dhxCatalogDataView.clearAll();
        }else {
            dhxCatalogDataView = dhxProductCatalogLayout.cells("a").attachDataView({
                type: {
                    template: "<center style='font-weight: normal'>#ProductName#<br><br><img src='#Image#' alt='#Description#' style='width:50px' ><br>#Price#</center>",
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

    var dataUrl = '<c:url value="sub_inputs_catalog_grid_data.jsp"/>';
    function loadInputCatalogDataGrid(organizationId) {
        if (organizationId > 0 && dhxInputsCatalogGridView ) {
            var url = dataUrl+"?organizationId="+organizationId;
            selectedOrganizationId = organizationId;
            dhxInputsCatalogGridView.clearAndLoad(url);
        }
    }


    function setupInputProductsGrid() {
        dhxProductDetailsLayout.cells("b").showHeader();
        dhxProductDetailsLayout.cells("b").setText("Catalog Registered Inputs");

        dhxInputsCatalogGridView = dhxProductDetailsLayout.cells("b").attachGrid();
        dhxInputsCatalogGridView.preventIECaching(true);
        dhxInputsCatalogGridView.setHeader("&nbsp;,Product,Retailer,Retail Price,Supplier, MSRP,In Catalog");
        dhxInputsCatalogGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/"/>");
        dhxInputsCatalogGridView.setSkin("dhx_skyblue");
        dhxInputsCatalogGridView.setColTypes("img,ro,ro,ro,ro,ro,ch");
        dhxInputsCatalogGridView.setColSorting("na,str,str,str,str,str,str");
        dhxInputsCatalogGridView.setInitWidths("20,260,260,80,260,80,100");
        dhxInputsCatalogGridView.setColAlign("left,left,left,center,left,center,center");

        dhxInputsCatalogGridView.init();
        //dhxInputsCatalogGridView.attachEvent("onCheck", updateInputCatalogEntry);
        dhxInputsCatalogGridView.attachEvent("onCheck", loadInputCatalogAddForm);
        dhxInputsCatalogGridView.attachEvent("onRowSelect", displayInputCatalogDetails);

    }


    function updateInputCatalogEntry(rowId, columnId, state) {
        try{
            var url = "<c:url value="./actions/actionUpdateInputCatalogActivation.jsp"/>?inputId="+rowId+"&state=" + state;
            var ajaxRequest = GetBrowserXMLHttpRequest();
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
        }catch(err){
            alert(err.message);
        }
    }


    function dataLoadingStarted(grid_obj) {
        moduleProgressOn();
    }

    function dataLoadingEnded(grid_obj) {
        moduleProgressOff();
    }


    function setupInputCatalogToolBar() {

        dhxInputCatalogToolbar.setIconsPath("<c:url value="/images/icons/" />");
        dhxInputCatalogToolbar.setSkin('dhx_skyblue');
        dhxInputCatalogToolbar.addButton('btnSearch', 1, "", "view.png", "view.png");
        dhxInputCatalogToolbar.setItemToolTip('btnSearch', 'Search for an input');
        dhxInputCatalogToolbar.disableItem("btnSearch");


        dhxInputCatalogToolbar.addInput("searchText", 2, "", 200);
        dhxInputCatalogToolbar.setItemToolTip('searchText', 'Type in search value and hit enter');
        dhxInputCatalogToolbar.addSeparator("sep", 3);

        dhxInputCatalogToolbar.addButton('btnCatalogAdd', 4, "Add To Catalog", "packages-new.png", "packages-new.png");
        dhxInputCatalogToolbar.setItemToolTip('btnCatalogAdd', 'Add an input into the catalog');
        dhxInputCatalogToolbar.addSeparator("sep", 5);

        dhxInputCatalogToolbar.addButton('btnRefreshCatalog', 6, "Refresh", "refresh.png", "refresh.png");
        dhxInputCatalogToolbar.setItemToolTip('btnRefreshCatalog', 'Refresh the catalog');

        dhxInputCatalogToolbar.addSeparator("sep3", 6);
        dhxInputCatalogToolbar.addButton('btnClose', 7, "Close", "button_close.gif", "button_close.gif");
        dhxInputCatalogToolbar.setItemToolTip('btnClose', 'Close');

        dhxInputCatalogToolbar.attachEvent("onClick", onInputCatalogButtonClick);
        dhxInputCatalogToolbar.attachEvent("onEnter", handleCatalogToolbarEnter);

        return true;
    }


    function setupInputSalesFarmerToolBar() {

        dhxInputSalesFarmerToolbar.setIconsPath("<c:url value="/images/icons/" />");
        dhxInputSalesFarmerToolbar.setSkin('dhx_skyblue');
        dhxInputSalesFarmerToolbar.addButton('btnSearch', 1, "", "view.png", "view.png");
        dhxInputSalesFarmerToolbar.setItemToolTip('btnSearch', 'Search for a  farmer');
        dhxInputSalesFarmerToolbar.disableItem("btnSearch");

        dhxInputSalesFarmerToolbar.addInput("searchText", 2, "", 200);
        dhxInputSalesFarmerToolbar.setItemToolTip('searchText', 'Type in search value and hit enter');
        dhxInputSalesFarmerToolbar.addSeparator("sep", 3);

        /*  dhxInputSalesFarmerToolbar.addButton('btnAdd', 4, "New Sale", "package_open-new.png", "package_open-new.png");
          dhxInputSalesFarmerToolbar.setItemToolTip('btnAdd', 'Create a new order');
          dhxInputSalesFarmerToolbar.addSeparator("sep", 5);*/

        dhxInputSalesFarmerToolbar.addButton('btnRefresh', 4, "Refresh", "refresh.png", "refresh.png");
        dhxInputSalesFarmerToolbar.setItemToolTip('btnRefresh', 'Refresh the list');

        dhxInputSalesFarmerToolbar.addSeparator("sep3", 5);
        dhxInputSalesFarmerToolbar.addButton('btnClose', 6, "Close", "button_close.gif", "button_close.gif");
        dhxInputSalesFarmerToolbar.setItemToolTip('btnClose', 'Close');

        dhxInputSalesFarmerToolbar.attachEvent("onClick", onFarmerToolbarButtonClick);
        dhxInputSalesFarmerToolbar.attachEvent("onEnter", handleSalesToolbarEnter);

        return true;
    }

    function setupInputSalesProductToolBar() {

        dhxInputSalesProductToolbar.setIconsPath("<c:url value="/images/icons/" />");
        dhxInputSalesProductToolbar.setSkin('dhx_skyblue');
        dhxInputSalesProductToolbar.addButton('btnSearch', 1, "", "view.png", "view.png");
        dhxInputSalesProductToolbar.setItemToolTip('btnSearch', 'Search for a  farmer');
        dhxInputSalesProductToolbar.disableItem("btnSearch");

        dhxInputSalesProductToolbar.addInput("searchText", 2, "", 200);
        dhxInputSalesProductToolbar.setItemToolTip('searchText', 'Type in search value and hit enter');
        dhxInputSalesProductToolbar.addSeparator("sep", 3);


        dhxInputSalesProductToolbar.addButton('btnRefresh', 6, "Refresh", "refresh.png", "refresh.png");
        dhxInputSalesProductToolbar.setItemToolTip('btnRefresh', 'Refresh the list');

        dhxInputSalesProductToolbar.addSeparator("sep3", 6);
        dhxInputSalesProductToolbar.addButton('btnClose', 7, "Close", "button_close.gif", "button_close.gif");
        dhxInputSalesProductToolbar.setItemToolTip('btnClose', 'Close');

        dhxInputSalesProductToolbar.attachEvent("onClick", onSalesProductToolbarButtonClick);
        dhxInputSalesProductToolbar.attachEvent("onEnter", handleInputSalesProductToolbarEnter);

        return true;
    }

    function setupInputGridToolBar() {

        dhxInputGridToolbar.setIconsPath("<c:url value="/images/icons/" />");
        dhxInputGridToolbar.setSkin('dhx_skyblue');
        dhxInputGridToolbar.addButton('btnSearch', 1, "", "view.png", "view.png");
        dhxInputGridToolbar.disableItem("btnSearch");


        dhxInputGridToolbar.addInput("searchText", 4, "", 200);
        dhxInputGridToolbar.setItemToolTip('btnSearch', 'Search for an input');
        dhxInputGridToolbar.setItemToolTip('searchText', 'Type in search value and hit enter');
        dhxInputGridToolbar.addSeparator("sep", 5);

        dhxInputGridToolbar.addButton('btnAdd', 6, "Add Distributor", "packages-new.png", "packages-new.png");
        dhxInputGridToolbar.setItemToolTip('btnAdd', 'Add an input into the catalog');
        dhxInputGridToolbar.addSeparator("sep", 7);

        dhxInputGridToolbar.addButton('btnRefreshDistributorGrid', 8, "Refresh", "refresh.png", "refresh.png");
        dhxInputGridToolbar.setItemToolTip('btnRefreshDistributorGrid', 'Refresh the distributors list');

        dhxInputGridToolbar.addSeparator("sep3", 9);
        dhxInputGridToolbar.addButton('btnClose', 10, "Close", "button_close.gif", "button_close.gif");
        dhxInputGridToolbar.setItemToolTip('btnClose', 'Close');

        dhxInputGridToolbar.attachEvent("onClick", onInputGridButtonClick);
        dhxInputGridToolbar.attachEvent("onEnter", handleGridToolbarEnter);
        return true;
    }



    /**
     *
     * @param itemId
     */
    function handleInputSalesProductToolbarEnter(itemId) {
        if (itemId === 'searchText') {
            var searchText = dhxInputSalesProductToolbar.getValue(itemId);
            var url = inputCatalogDataUrl + "?filterText=" + searchValue;
            dhxCatalogDataView.clearAll();
            dhxCatalogDataView.load(url,formatCatalogItems);
        }
    }


    /**
     *
     * @param itemId
     */
    function handleSalesToolbarEnter(itemId) {
        if (itemId === 'searchText') {
            var searchText = dhxInputSalesFarmerToolbar.getValue(itemId);
            searchFarmerList(searchText);
        }
    }

    /**
     *
     * @param itemId
     */
    function handleCatalogToolbarEnter(itemId) {
        if (itemId === 'searchText') {
            var inputName = dhxInputCatalogToolbar.getValue(itemId);
            searchInputCatalog(inputName);
        }
    }

    /**
     *
     * @param searchValue
     */
    function searchInputCatalog(searchValue) {
        searchValue = (searchValue != null) ? searchValue : "";
        var url = inputCatalogDataUrl + "?filterText=" + searchValue;
        dhxCatalogDataView.clearAll();
        dhxCatalogDataView.load(url,formatCatalogItems);
    }

    /**
     *
     * @param searchValue
     */
    function searchFarmerList(searchValue) {
        searchValue = (searchValue != null) ? searchValue : "";
        var url = buyingPopulationGridUrl + "?filterText=" + searchValue;
        dhxProductSalesBuyingPopulationGrid.clearAll();
        dhxProductSalesBuyingPopulationGrid.loadXML(url,null);
    }

    /**
     *
     * @param itemId
     */
    function handleGridToolbarEnter(itemId) {
        if (itemId === 'searchText') {
            var inputName = dhxInputGridToolbar.getValue(itemId);
            searchInputCatalog(inputName);
        }
    }

    /**
     *
     * @param searchValue
     */
    function searchInputGrid(searchValue) {
        searchValue = (searchValue != null) ? searchValue : "";
        var url = dataUrl + "?filterText=" + searchValue;
        dhxInputsCatalogGridView.clearAndLoad(url);
    }

    function refreshCatalogGrid(){
        loadInputCatalogDataGrid(selectedOrganizationId);
    }

    function onInputCatalogButtonClick(buttonId) {

        switch (buttonId) {

            case 'btnCatalogAdd' : {
                loadInputCatalogAddForm();
            }
                break;

            case 'btnRefreshCatalog' : {
                refreshCatalog();
            }
                break;

            case 'btnClose' : {
                loadNoContext();
            }
                break;
            default: {
                filterText = buttonId;
                var searchValue = dhxInputCatalogToolbar.getValue("searchText");
                searchInputCatalog(searchValue);
                setFilterMode(stateMap[buttonId]);
            }
                break;
        }
    }

    function onFarmerToolbarButtonClick(buttonId) {

        switch (buttonId) {

            case 'btnAdd' : {
                loadInputCatalogAddForm();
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
                var searchValue = dhxInputSalesFarmerToolbar.getValue("searchText");
                searchFarmerList(searchValue);
                setFilterMode(stateMap[buttonId]);
            }
                break;
        }
    }

    function onSalesProductToolbarButtonClick(buttonId) {

        switch (buttonId) {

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
                var searchValue = dhxInputSalesFarmerToolbar.getValue("searchText");
                searchFarmerList(searchValue);
                setFilterMode(stateMap[buttonId]);
            }
                break;
        }
    }

    function onInputGridButtonClick(buttonId) {

        switch (buttonId) {

            case 'btnAdd' : {
                loadInputCatalogAddForm();
            }
                break;

            case 'btnRefreshDistributorGrid' : {
                refreshDistributorsGrid();
            }
                break;

            case 'btnClose' : {
                loadNoContext();
            }
                break;
            default: {
                filterText = buttonId;
                var searchValue = dhxInputCatalogToolbar.getValue("searchText");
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

    function refreshCatalog(){
        loadInputCatalogDataView();
    }

    function refreshDistributorsGrid(){
        loadRetailersGrid();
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


    function closeProductOrderWindow(reload) {
        if (dhtmlxWin) {
            dhtmlxWin.close();
        }
        if (reload) {
            location.reload();
        }
    }

    var loadAddInputWins;
    var loadAddInputDhtmlxWin;

    function loadInputCatalogAddForm(rId,cInd,state) {
        try {
            var title = "Input Catalog Registration";
            var srcURL = '<c:url value="registerInputInCatalogForm.jsp?inputId="/>'+rId;
            var width = screen.availWidth*0.20334;
            var height = screen.availHeight*0.28;

            loadAddInputWins = new dhtmlXWindows();
            loadAddInputDhtmlxWin = loadAddInputWins.createWindow("loadAddInputFormWinDialog", 0, 0, width, height);
            loadAddInputDhtmlxWin.attachURL(srcURL);
            loadAddInputDhtmlxWin.setText(title);
            //loadAddInputDhtmlxWin.button("park").hide();
            loadAddInputDhtmlxWin.centerOnScreen();
            loadAddInputDhtmlxWin.denyResize();
        }catch(err){
            alert( err.message);
        }

    }

    function setFilterMode(filterMode) {
        dhxInputCatalogToolbar.setItemText('btnLabel', "( " + filterMode + " )");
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
        document.cookie = 'LastViewedAdminInputTabCookie=' + tabId + '; expires=${cookieExpiry}; path=/';
        return true;
    }

    function setLastViewedInputTab(tabbar){
        //now let's see what the user was looking at last before we set the active
        var activeTab =  '${cookie.LastViewedAdminInputTabCookie.value}';
        if(activeTab){
            if(activeTab.indexOf(productDetails)>-1){
                tabbar.setTabActive(productDetails);
            }else if(activeTab.indexOf(productCatalog)>-1){
                tabbar.setTabActive(productCatalog);
            }else if(activeTab.indexOf(productSales)>-1){
                tabbar.setTabActive(productSales);
            }
        }else{
            tabbar.setTabActive(productSales);
        }
        return true;
    }


</script>

<body onload="setupLayout();"></body>
</html>