<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 22, 2010
  Time: 3:10:12 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jstl/sql" %>


<html>
<head><title>Simple jsp page</title></head>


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


<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/datagrid/codebase/skins/dhtmlxgrid_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn_bricks.css"/>">

<script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgridcell.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_start.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>
<script type="text/javascript" src="<c:url value="/javascript/ajax-script.js"/>"></script>
<!--------for the alerts-------->
<script type="text/javascript" src="<c:url value="/javascript/sweetalert.js"/>"></script>

<script type="text/javascript" src="http://ajax.googleapis.com/ajax/libs/jquery/1.9.1/jquery.js"></script>
<script type="text/javascript">

    var dhxModuleLayout, dhxLayoutCenter;
    var dhxAssetAttributesGridView;
    var dhxToolbar;
    var dhtmlxWin;
    var searchField;
    var filterText = "";
    var stateMap;
    var gridUrl = '<c:url value="sub_production_assets_grid.jsp"/>';
    var harvestedGridUrl = '<c:url value="sub_production_assets_grid.jsp"/>';





    var dhxWins;
    function launchDHXWindow(w, h, srcURL, resizable, title) {
        dhxWins = new dhtmlXWindows();
        dhtmlxWin = dhxWins.createWindow("launchWinDialog", 0, 0, w, h);

        dhtmlxWin.attachURL(srcURL);
        dhtmlxWin.setText(title);
        dhtmlxWin.button("park").hide();
        dhtmlxWin.centerOnScreen();
        dhtmlxWin.isMovable();
        dhtmlxWin.denyMove();
        if (resizable) {
            dhtmlxWin.allowResize();
        }else {
            dhtmlxWin.denyResize();
        }

        dhtmlxWin.attachEvent("onClose", function(dhxWins){
            //alert("Attempting to close");
            return true;
        });
        return false;
    }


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
        dhxModuleLayout = new dhtmlXLayoutObject(document.body, "1C");
        dhxToolbar = dhxModuleLayout.cells("a").attachToolbar();
        setupToolBar(dhxToolbar);
        var width = screen.availWidth * 0.25;
        dhxLayoutCenter = dhxModuleLayout.cells("a").attachLayout("2U");
        dhxLayoutCenter.cells("a").setWidth(width);
        displayAssetFarmers();
        loadAssetsGrid();
        return true;
    }

    function setupModuleContentPane(layout) {
        var width = screen.availWidth * 0.25;
        layout.cells("a").hideHeader();
        layout.cells("b").hideHeader();
        layout.cells("c").hideHeader();
        layout.cells("a").setWidth(width);
        layout.cells("b").setWidth(width);
        layout.cells("b").attachURL("<c:url value="NoContext.jsp?moduleIcon=${param.moduleIcon}"/>");
        layout.cells("c").attachURL("<c:url value="farmer-assets/NoContext.jsp?moduleIcon=${param.moduleIcon}"/>");

    }

    function loadNoContext() {
        dhxLayoutCenter.cells("b").attachURL("<c:url value="NoContext.jsp?moduleIcon=${param.moduleIcon}"/>");
    }

    function loadAssetsGrid() {
        searchField = (searchField != null) ? searchField : "";
        dhxLayoutCenter.cells("a").showHeader();
        dhxLayoutCenter.cells("a").setText("Registered Assets");
        var url = gridUrl + "?searchField=" + searchField + "&filterText=" + filterText;
        dhxLayoutCenter.cells("a").attachURL(url);
    }


    function setupToolBar(toolbar) {

        toolbar.setIconsPath("<c:url value="/images/icons/" />");
        toolbar.setSkin('dhx_skyblue');
        toolbar.addButton('btnSearch', 1, "", "view.png", "view.png");
        toolbar.disableItem("btnSearch");
        toolbar.addInput("searchText", 4, "", 200);
        toolbar.setItemToolTip('btnSearch', 'Search for an load');
        toolbar.setItemToolTip('searchText', 'Type in search value and hit enter');
        toolbar.addSeparator("sep", 5);
        toolbar.addButton('btnAdd', 6, "Add", "link-add.png", "link-add.png");
        toolbar.setItemToolTip('btnAdd', 'Add a new asset type');
        toolbar.addSeparator("sep", 7);
        toolbar.addButton('btnEdit', 6, "Edit", "button_edit.gif", "button_edit.gif");
        toolbar.setItemToolTip('btnEdit', 'Edit Farmer assets');
        toolbar.disableItem("btnEdit");
        toolbar.addSeparator("sep", 7);
        toolbar.addButton('btnRefresh', 8, "Refresh", "refresh.png", "refresh.png");
        toolbar.setItemToolTip('btnRefresh', 'Refresh the inbox');
        toolbar.addSeparator("sep3", 9);
        toolbar.addButton('btnClose', 10, "Close", "button_close.gif", "button_close.gif");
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
            var searchValue = dhxToolbar.getValue(itemId);
            searchSchemes(searchValue);
        }
    }

    /**
     *
     * @param searchValue
     */
    function searchSchemes(searchValue) {
        searchValue = (searchValue != null) ? searchValue : "";
        var url = gridUrl + "?searchField=" + searchValue + "&filterText=" + filterText;
        dhxLayoutCenter.cells("a").attachURL(url);
    }

    function onButtonClick(buttonId) {

        switch (buttonId) {

            case 'btnAdd' : {
                loadAddSchemeForm();
            }
                break;
            case 'btnEdit' : {

                function getSelectedRowId(name) {
                    var pairs = document.cookie.split("; "),
                        count = pairs.length, parts;
                    while (count--) {
                        parts = pairs[count].split("=");
                        if (parts[0] === name)
                            return parts[1];
                    }
                    return false;
                }
                var assetId = getSelectedRowId("selectedFarmerAssetRowId");
                launchDHXWindow(450, 350, '<c:url value='editFarmerAssetsForm.jsp?assetId='/>'+assetId, 0, 'Edit Farmer Assets');
            }
                break;

            case 'btnRefresh' : {
                loadAssetsGrid();
                loadNoContext();
                dhxToolbar.disableItem("btnEdit");
            }
                break;

            case 'btnClose' : {
                loadNoContext();
            }
                break;
            default: {
                filterText = buttonId;
                var searchValue = dhxToolbar.getValue("searchText");
                searchSchemes(searchValue);
                setFilterMode(stateMap[buttonId]);
            }
                break;
        }
    }

    function loadAddSchemeForm() {
        dhxLayoutCenter.cells("b").attachURL("<c:url value="createAssetTypeForm.jsp"/>");
    }

    /*-------------------------------TabBar-------------------------------------------------------------*/
    var assetTabbar, assetView, viewAssetTypeFarmerTab;
    var assetViewCell;

    function displayAssetFarmers(assetId, farmerId) {
        assetTabbar = dhxLayoutCenter.cells("b").attachTabbar();
        setUpAssetTab(assetTabbar, assetId, farmerId);

    }


    function setUpAssetTab(assetTabbar, assetId, farmerId) {
        assetTabbar.addTab("viewAssetTab", "Detail", "150px");
        assetTabbar.addTab("editAssetTab", "Configurations", "150px");
        assetTabbar.setImagePath("<c:url value="/dhtmlx/dhtmlxTabbar/codebase/imgs/"/>");
        setUpAssetViewTab('viewAssetTab', assetTabbar, assetId);
        setUpAssetEditTab('editAssetTab', assetTabbar, assetId);
        assetTabbar.setTabActive('editAssetTab');
        assetTabbar.setTabActive('viewAssetTab');
        assetTabbar.attachEvent("onSelect", setActiveTabCookie);
        setLastViewedTab(assetTabbar);

    }

    //Get saved cookies and split by specifc name
    function getCookieData(name) {
        var pairs = document.cookie.split("; "),
            count = pairs.length, parts;
        while (count--) {
            parts = pairs[count].split("=");
            if (parts[0] === name)
                return parts[1];
        }
        return false;
    }


    function setLastViewedTab(tabbar) {
        //now let's see what the user was looking at last before we set the active
        var activeTab = getCookieData("LastViewedDetailsAndConfigurationsProfileTab");
        if (activeTab) {
            if (activeTab.indexOf('viewAssetTab') > -1) {
                tabbar.setTabActive('viewAssetTab');
            } else if (activeTab.indexOf('editAssetTab') > -1) {
                tabbar.setTabActive('editAssetTab');
            } else {
                tabbar.setTabActive('viewAssetTab');
            }
        } else {
            tabbar.setTabActive('viewAssetTab');
        }
        return true;
    }


    var dhxAssetYieldsGridView;
    var selectedAssetTypeID;
    function setUpAssetViewTab(name, tabbar, assetTypeId) {
        selectedAssetTypeID = assetTypeId;
        viewAssetTypeFarmerTab = tabbar.cells(name).attachLayout("2U");
        viewAssetTypeFarmerTab.cells("a").setWidth(400);
        viewAssetTypeFarmerTab.cells("a").hideHeader();
        viewAssetTypeFarmerTab.cells("b").hideHeader();
        viewAssetTypeFarmerTab.cells("a").attachURL("<c:url value="NoContext.jsp?moduleIcon=${param.moduleIcon}"/>");
        viewAssetTypeFarmerTab.cells("b").attachURL("<c:url value="farmer-assets/NoContext.jsp?moduleIcon=${param.moduleIcon}"/>");

        var displayRows = 100;
        var dataUrl = "<c:url value="farmers/sub_production_asset_farmers_grid_data.jsp"/>?assetTypeId=" + assetTypeId + "&count=" + displayRows;
        if (assetTypeId > 0) {
            dhxAssetYieldsGridView = viewAssetTypeFarmerTab.cells("a").attachGrid();
            dhxAssetYieldsGridView.setHeader("&nbsp;,Name,NRC,Units,Report");
            dhxAssetYieldsGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxAssetYieldsGridView.setSkin("dhx_skyblue");
            dhxAssetYieldsGridView.setColTypes("img,ro,ro,ro,ch");
            dhxAssetYieldsGridView.setColSorting("na,str,str,str,str");
            dhxAssetYieldsGridView.setInitWidths("20,150,90,50,50");
            dhxAssetYieldsGridView.setColAlign("center,left,left,left,center");
            dhxAssetYieldsGridView.attachEvent("onRowSelect",doOnRowSelected);
            dhxAssetYieldsGridView.attachEvent("onXLS", dataLoadingStarted);
            dhxAssetYieldsGridView.attachEvent("onXLE", dataLoadingEnded);
            dhxAssetYieldsGridView.attachEvent("onCheckBox",function(rowId,checkBoxColumn,state){
                subscribeForReport(rowId,state);
            });
            dhxAssetYieldsGridView.init();
            dhxAssetYieldsGridView.clearAndLoad(dataUrl);
        }

     }

    function doOnRowSelected(rowId) {
        displayFarmerAssets(rowId, selectedAssetTypeID,true);
        dhxToolbar.disableItem("btnEdit");
    }




    function subscribeForReport(farmerId,checked){
        var subscribe = true;
        if(checked) {
            launchDHXWindow(450, 250, '<c:url value="addFarmerEmailAddressForm.jsp"/>?subscribe='+subscribe+'&farmerId='+farmerId+'&selectedAssetTypeID='+selectedAssetTypeID+ '', 0, 'Add Farmer Report Email Address');
        }else{
            var assetTypeId = selectedAssetTypeID;
            unsubscribeFarmer(farmerId,assetTypeId);
        }
    }

    //toast alert if email as been saved
    function emailSavedSuccessfulToast() {
        const Toast = Swal.mixin({
            toast: true,
            position: 'Top-center',
            showConfirmButton: false,
            timer: 2000,
            timerProgressBar: true,
            onOpen: (toast) => {
            toast.addEventListener('mouseenter', Swal.stopTimer);
            toast.addEventListener('mouseleave', Swal.resumeTimer)
        }
    });

        Toast.fire({
            icon: 'success',
            title: '<font face="verdana">Email Saved</font>',
            width:400
        })
    }



    //toast confirmation alert when report unchecked
    function unsubscribeFarmer(farmerId,assetTypeId) {
        var selectedAssetTypeId = assetTypeId;

        Swal.fire({
            title: '<font face="verdana">Are you sure?</font>',
            html:'<font face="verdana">You want to unsubscribe farmer..?</font>',
            icon: 'warning',
            showCancelButton: true,
            confirmButtonColor: '#1B5E20',
            cancelButtonColor: '#e65100',
            confirmButtonText: 'Yes'
        }).then((result) => {
            if (result.value) {

            //ajax call to pass data  to the saving script
            var url = "<c:url value="actions/actionAddFarmerReportEmail.jsp"/>";
            $.ajax({
                url: url,
                method:"GET",
                data: {farmerId:farmerId,subscribe:false},
                success: function () {
                    //if ajax call returns success,alert user that email as been saved
                    const Toast = Swal.mixin({
                        toast: true,
                        position: 'center',
                        showConfirmButton: false,
                        timer: 2000,
                        timerProgressBar: true,
                        onOpen: (toast) => {
                        toast.addEventListener('mouseenter', Swal.stopTimer);
                        toast.addEventListener('mouseleave', Swal.resumeTimer)
                    }
                });

                    Toast.fire({
                        icon: 'success',
                        title: '<font face="verdana">Farmer Unsubscribed Successfully</font>',
                        width:500,
                    })


                },
                error: function () {
                    //if unsubscribing farmer returns error from server, alert users something went wrong.
                    Swal.fire({
                        showConfirmButton: true,
                        icon: 'warning',
                        title: '<font face="verdana">Operation Failed</font>',
                        height: 100

                    })
                }
            });

        }else{
            //if user selects cancle reload details tab
            displayAssetFarmers(selectedAssetTypeId,farmerId);
        }
    })

    }



    var dhxFarmerAssetsGridView, dhxFarmerAssetsView;
    function displayFarmerAssets(farmerId, assetTypeID, reportSubscribed) {
        if(assetTypeID) {
            selectedAssetTypeID = assetTypeID;
        }
        if(!reportSubscribed){
            reportSubscribed = false;
        }
        dhxFarmerAssetsView = viewAssetTypeFarmerTab.cells("b").attachLayout("2E");
        dhxFarmerAssetsView.cells("a").setWidth(440);
        dhxFarmerAssetsView.cells("a").setHeight(300);
        dhxFarmerAssetsView.cells("a").hideHeader();
        dhxFarmerAssetsView.cells("b").hideHeader();
        dhxFarmerAssetsView.cells("a").attachURL("<c:url value="farmer-assets/NoContext.jsp?moduleIcon=${param.moduleIcon}"/>");


        var displayRows = 100;
        var qString = "<c:url value="farmer-assets/sub_farmer_production_assets_grid_data.jsp"/>?assetTypeID=" + assetTypeID + "&farmerId=" + farmerId + "&count=" + displayRows;

        if (farmerId > 0) {
            dhxFarmerAssetsGridView = dhxFarmerAssetsView.cells("a").attachGrid();
            dhxFarmerAssetsGridView.setHeader("&nbsp;,Asset Reference,Asset Type,Units, Cooperative,Owner,Registered,Last yield,Yield#");
            dhxFarmerAssetsGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            dhxFarmerAssetsGridView.setSkin("dhx_skyblue");
            dhxFarmerAssetsGridView.setColTypes("img,ro,ro,ro,ro,ro,ro,ro,ro");
            dhxFarmerAssetsGridView.setColSorting("na,str,str,str,str,str,str,str,int");
            dhxFarmerAssetsGridView.setInitWidths("20,150,150,50,150,150,110,100,50");
            dhxFarmerAssetsGridView.setColAlign("center,left,left,left,left,left,left,left,right");
            dhxFarmerAssetsGridView.attachEvent("onRowSelect", doOnFarmerSelected);
            dhxFarmerAssetsGridView.attachEvent("onXLS", dataLoadingStarted);
            dhxFarmerAssetsGridView.attachEvent("onXLE", dataLoadingEnded);
            dhxFarmerAssetsGridView.init();
            dhxFarmerAssetsGridView.clearAndLoad(qString);
        }


        /-----------------------Farmer Dashboard And Email Configurations Tabbar---------------------------------------------/
        var farmerDashboardAndEmailConfigurationTabbar = dhxFarmerAssetsView.cells("b").attachTabbar();
        setUpFarmerDashboardAndEditEmailTab(farmerDashboardAndEmailConfigurationTabbar, farmerId);


        function setUpFarmerDashboardAndEditEmailTab(farmerDashboardAndEmailConfigurationTabbar, farmerId) {
            farmerDashboardAndEmailConfigurationTabbar.addTab("viewFarmerDashBoardTab", "Farmer Dashboard", "150px");
            farmerDashboardAndEmailConfigurationTabbar.addTab("viewEmailConfigurationTab", "Email Configurations ", "150px");
            farmerDashboardAndEmailConfigurationTabbar.setImagePath("<c:url value="/dhtmlx/dhtmlxTabbar/codebase/imgs/"/>");
            setupFarmerDashboardTab('viewFarmerDashBoardTab', farmerDashboardAndEmailConfigurationTabbar, farmerId);
            setupFarmerEditEmailTab('viewEmailConfigurationTab', farmerDashboardAndEmailConfigurationTabbar, farmerId);
            farmerDashboardAndEmailConfigurationTabbar.setTabActive('viewFarmerDashBoardTab');
            farmerDashboardAndEmailConfigurationTabbar.setTabActive('viewEmailConfigurationTab');
            farmerDashboardAndEmailConfigurationTabbar.attachEvent("onSelect", setActiveTabCookie);
            setLastViewedFarmerDashboardAndEmailConfigurationTabbar(farmerDashboardAndEmailConfigurationTabbar);
        }

        function setLastViewedFarmerDashboardAndEmailConfigurationTabbar(tabbar) {
            var activeTab = getCookieData("LastViewedTabFarmerDashboardAndEmailConfigurationProfileTab");
            if (activeTab) {
                if (activeTab.indexOf('viewFarmerDashBoardTab') > -1) {
                    tabbar.setTabActive('viewFarmerDashBoardTab');
                } else if (activeTab.indexOf('viewEmailConfigurationTab') > -1) {
                    tabbar.setTabActive('viewEmailConfigurationTab');
                } else {
                    tabbar.setTabActive('viewFarmerDashBoardTab');
                }
            } else {
                tabbar.setTabActive('viewFarmerDashBoardTab');
            }
            return true;
        }

        function setActiveTabCookie(tabId) {
            var cookieEntry = 'LastViewedTabFarmerDashboardAndEmailConfigurationProfileTab=' + tabId + '; expires=${cookieExpiry}; path=/';
            document.cookie = cookieEntry;
            return true;
        }

        function setupFarmerDashboardTab(name, tabbar, farmerId) {
            if(farmerId > 0) {
                dhxAssetAttributesGridView = tabbar.cells(name).attachURL("<c:url value="dashboard/sub_farmer_dashboard.jsp"/>?farmerId=" + farmerId+"&assetTypeID="+assetTypeID);
            }else {
                dhxAssetAttributesGridView = tabbar.cells(name).attachURL("<c:url value="NoContext.jsp"/>?moduleIcon=${param.moduleIcon}");
            }
        }

        function setupFarmerEditEmailTab(name, tabbar, farmerId) {
            if(farmerId > 0) {
                dhxAssetAttributesGridView = tabbar.cells(name).attachURL("<c:url value="editFarmerReportEmailAddress.jsp"/>?farmerId=" + farmerId);
            }else {
                dhxAssetAttributesGridView = tabbar.cells(name).attachURL("<c:url value="NoContext.jsp"/>?moduleIcon=${param.moduleIcon}");
            }
        }


        /-------------------------------------------------------------------------------------------------/




    }

    function doOnFarmerSelected(rowId) {
        setupAssetAttributes(rowId);
        enableEditButton("btnEdit");
        setLastClickedIDCookie(rowId);

    }


    function setLastClickedIDCookie(rowId) {
        var cookieEntry = 'selectedFarmerAssetRowId=' + rowId + '; expires=${cookieExpiry}; path=/';
        document.cookie = cookieEntry;
        return true;
    }


    function enableEditButton(button) {
        dhxToolbar.enableItem(button);
    }




    //Tabber Asset Attribute tabs
    function setupAssetAttributes(assetId) {
        assetAttributeAndYieldTabbar = dhxFarmerAssetsView.cells("b").attachTabbar();
        setUpAssetAttributeAndYieldTab(assetAttributeAndYieldTabbar, assetId);
    }

    var assetAttributeAndYieldTabbar, assetAttributeTab, assetYieldsTab;
    function setUpAssetAttributeAndYieldTab(assetAttributeAndYieldTabbar, assetId) {
        assetAttributeAndYieldTabbar.addTab("viewAssetAttributeTab", "Asset Dashboard", "150px");
        assetAttributeAndYieldTabbar.addTab("viewAssetYieldsTab", "Asset Yields", "150px");
        assetAttributeAndYieldTabbar.setImagePath("<c:url value="/dhtmlx/dhtmlxTabbar/codebase/imgs/"/>");
        setupAssetAttributesTab('viewAssetAttributeTab', assetAttributeAndYieldTabbar, assetId);
        setupAssetYieldsTab('viewAssetYieldsTab', assetAttributeAndYieldTabbar, assetId);
        assetAttributeAndYieldTabbar.setTabActive('viewAssetAttributeTab');
        assetAttributeAndYieldTabbar.setTabActive('viewAssetYieldsTab');
        assetAttributeAndYieldTabbar.attachEvent("onSelect", setActiveTabCookie);
        setLastViewedAttributeAndYieldTabbar(assetAttributeAndYieldTabbar);
    }




    function setLastViewedAttributeAndYieldTabbar(tabbar) {
        var activeTab = getCookieData("LastViewedTabAttributeProfileTab");
        if (activeTab) {
            if (activeTab.indexOf('viewAssetAttributeTab') > -1) {
                tabbar.setTabActive('viewAssetAttributeTab');
            } else if (activeTab.indexOf('viewAssetYieldsTab') > -1) {
                tabbar.setTabActive('viewAssetYieldsTab');
            } else {
                tabbar.setTabActive('viewAssetAttributeTab');
            }
        } else {
            tabbar.setTabActive('viewAssetAttributeTab');
        }
        return true;
    }

    function setActiveTabCookie(tabId) {
        var cookieEntry = 'LastViewedTabAttributeProfileTab=' + tabId + '; expires=${cookieExpiry}; path=/';
        document.cookie = cookieEntry;
        return true;
    }



    function setupAssetAttributesTab(name, tabbar, assetId) {
        if(assetId > 0) {
            dhxAssetAttributesGridView = tabbar.cells(name).attachURL("<c:url value="dashboard/sub_farmer_asset_dashboard.jsp"/>?assetId=" + assetId);
        }else {
            dhxAssetAttributesGridView = tabbar.cells(name).attachURL("<c:url value="NoContext.jsp"/>?moduleIcon=${param.moduleIcon}");
        }
    }


    function setupAssetYieldsTab(name, tabbar, assetId) {
        var displayRows = 100;
        var qString = "<c:url value="farmer-assets/sub_farmer_production_assets_yields_grid_data.jsp"/>?assetId="+assetId;
        dhxAssetYieldsGridView = tabbar.cells(name).attachGrid();
        dhxAssetYieldsGridView.setHeader("&nbsp;,Asset,Commodity Name,Units,Uom,Yield Date,Edit Mail");
        dhxAssetYieldsGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
        dhxAssetYieldsGridView.setSkin("dhx_skyblue");
        dhxAssetYieldsGridView.setColTypes("img,ro,ro,ro,ro,ro,ro");
        dhxAssetYieldsGridView.setColSorting("na,str,str,str,str,str,date");
        dhxAssetYieldsGridView.setInitWidths("20,150,150,150,110,110,110");
        dhxAssetYieldsGridView.setColAlign("center,left,left,left,left,left,left");
        dhxAssetYieldsGridView.attachEvent("onRowSelect", doOnRowSelected);
        dhxAssetYieldsGridView.attachEvent("onXLS", dataLoadingStarted);
        dhxAssetYieldsGridView.attachEvent("onXLE", dataLoadingEnded);
        dhxAssetYieldsGridView.init();
        dhxAssetYieldsGridView.clearAndLoad(qString);
    }


    function dataLoadingStarted(grid_obj) {
        //parent.districtLayoutProgressOn();
    }

    function dataLoadingEnded(grid_obj) {
        //parent.districtLayoutProgressOff();
    }

    //end of Tabber Asset Attribute
    function setUpAssetEditTab(name, tabbar, assetId) {
        assetView = tabbar.cells(name).attachLayout("1C");
        assetViewCell = assetView.cells('a');
        assetViewCell.hideHeader();
        assetViewCell.attachURL("<c:url value="editAssetForm.jsp"/>?assetId=" + assetId);
    }

    /*-------------------------------EndTabBar-----------------------------------------------------------*/

    function setFilterMode(filterMode) {
        dhxToolbar.setItemText('btnLabel', "( " + filterMode + " )");
    }

    function moduleProgressOn() {
        if (parent && typeof parent.applicationProgressOn === 'function') {
            parent.applicationProgressOn();
        }
    }

    function moduleProgressOff() {
        if (parent && typeof parent.applicationProgressOff === 'function') {
            parent.applicationProgressOff();
        }
    }

    function childProgressOn() {
        dhxLayoutCenter.cells("b").progressOn();
    }

    function childProgressOff() {
        dhxLayoutCenter.cells("b").progressOff();
    }

</script>
<body onload="setupLayout();"></body>
</html>