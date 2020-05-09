<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<html>
<head>
    <title>SACCO</title>

    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlx.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/layout/codebase/skins/dhtmlxlayout_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/windows/codebase/skins/dhtmlxwindows_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">

    <script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcommon.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcontainer.js"/>"></script>


    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/skins/dhtmlxgrid_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn_bricks.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid_skins.css"/>">


    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxcommon.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgridcell.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_start.js"/>"></script>


    <style>
        /* it s important to set width/height to 100% for full-screen init */
        html, body {
            width: 100%;
            height: 100%;
            margin: 0px;
            overflow: hidden;
        }

    </style>

    <script type="text/javascript">

        var dhxModuleLayout, dhxLayoutCenter;
        var saccoMeetingAndMemberTabbar,saccoAttendanceWindowGrid,sacoMemberWindowGrid,saccoloadGroupMeetingDetailsWindowGrid,saccoLoanIssuedWindowGrid,saccoLoanRepaymentWindowGrid,saccoSharePurchaseWindowGrid, saccoMeetingWindowGrid,sacoMeetingTab,saccoMemberTab;
        var saccoGroupWindowGridView,sacMemberDetailsTabbar,viewProfileTab,viewAttendanceTab,viewSharePurchaseTab,viewLoanRepaymentTab,viewLoansIssuedTab;

        var productsTabName = "productsTabName";
        var productsTab;


        function setupLayout() {
            dhxModuleLayout = new dhtmlXLayoutObject(document.body, "1C");
            dhxLayoutCenter = dhxModuleLayout.cells("a").attachLayout("3W");
            dhxToolbar = dhxModuleLayout.cells("a").attachToolbar();
            setupToolBar(dhxToolbar);
            setupGroupLayout(dhxLayoutCenter);
            setupSaccoMeetingAndMemberTabbar();
            setupSaccoMemberDetailsTabbar();
        }

        var getGroupGridUrl = "<c:url value="groups/sub_sacco_groups_grid_data.jsp"/>";
        function setupGroupLayout(dhxLayoutCenter) {
            dhxLayoutCenter.cells("a").setWidth(200);
            dhxLayoutCenter.cells("a").setText("Group Saving");
            saccoGroupWindowGridView = dhxLayoutCenter.cells("a").attachGrid();
            saccoGroupWindowGridView.setHeader("Status,Saving Group");
            saccoGroupWindowGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            saccoGroupWindowGridView.setSkin("dhx_skyblue");
            saccoGroupWindowGridView.setColTypes("img,ro");
            saccoGroupWindowGridView.setColSorting("na,str");
            saccoGroupWindowGridView.setInitWidths("50,150");
            saccoGroupWindowGridView.setColAlign("center,left");
            saccoGroupWindowGridView.attachEvent("onRowSelect", doOnGroupSelected);
            saccoGroupWindowGridView.attachEvent("onXLS", dataLoadingStarted);
            saccoGroupWindowGridView.attachEvent("onXLE", dataLoadingEnded);
            saccoGroupWindowGridView.init();
            saccoGroupWindowGridView.clearAndLoad(getGroupGridUrl);
        }

        function dataLoadingStarted(grid_obj) {
            //parent.districtLayoutProgressOn();
        }

        function dataLoadingEnded(grid_obj) {
            //parent.districtLayoutProgressOff();
        }

        function doOnGroupSelected(rowId, cellInd) {
            setupSaccoMeetingAndMemberTabbar(rowId);
        }

        function setupSaccoMeetingAndMemberTabbar(groupId) {
            saccoMeetingAndMemberTabbar = dhxLayoutCenter.cells("b").attachTabbar();
            dhxLayoutCenter.cells("b").setWidth(650);
            setupSaccoMeetingAndMemberTab(saccoMeetingAndMemberTabbar,groupId);
        }



        function setupSaccoMeetingAndMemberTab(saccoMeetingAndMemberTabbar, groupId)
        {
            saccoMeetingAndMemberTabbar.addTab("viewMeetingTab","Meeting","150px");
            saccoMeetingAndMemberTabbar.addTab("viewMemberTab","Member","150px");
            saccoMeetingAndMemberTabbar.addTab(productsTabName,"Product Subscriptions","150px");
            saccoMeetingAndMemberTabbar.setImagePath("<c:url value="/dhtmlx/dhtmlxTabbar/codebase/imgs/"/>");
            setupMeetingTab('viewMeetingTab',saccoMeetingAndMemberTabbar,groupId);
            setupMemberTab('viewMemberTab',saccoMeetingAndMemberTabbar,groupId);
            setupProductsTab(productsTabName,saccoMeetingAndMemberTabbar,groupId);
            saccoMeetingAndMemberTabbar.setTabActive('viewMeetingTab');
            saccoMeetingAndMemberTabbar.setTabActive('viewMemberTab');
            saccoMeetingAndMemberTabbar.setTabActive(productsTabName);
            setLastViewedAdminMemberAndMeetingProfileTab(saccoMeetingAndMemberTabbar);
            saccoMeetingAndMemberTabbar.attachEvent("onSelect",setActiveTabCookieMemberAndMeeting);
        }


        //Get saved cookies and split by specifc name
        function getCookieDataMemberAndMeeting( name ) {
            var pairs = document.cookie.split("; "),
                count = pairs.length, parts;
            while ( count-- ) {
                parts = pairs[count].split("=");
                if ( parts[0] === name )
                    return parts[1];
            }
            return false;
        }


        function setLastViewedAdminMemberAndMeetingProfileTab(tabbar){
            //now let's see what the user was looking at last before we set the active
            var activeTab = getCookieDataMemberAndMeeting("LastViewedSacoAdminMemberAndMeetingProfileTab");
            if(activeTab){
                if(activeTab.indexOf('viewMeetingTab')>-1){
                    tabbar.setTabActive('viewMeetingTab');
                }else if(activeTab.indexOf(productsTabName)>-1){
                    tabbar.setTabActive(productsTabName);
                }else if(activeTab.indexOf('viewMemberTab')>-1){
                    tabbar.setTabActive('viewMemberTab');
                }else{
                    tabbar.setTabActive('viewMeetingTab');
                }
            }else{
                tabbar.setTabActive('viewMeetingTab');
            }
            return true;
        }

        function setActiveTabCookieMemberAndMeeting(tabId){
            var cookieEntry = 'LastViewedSacoAdminMemberAndMeetingProfileTab='+tabId+'; expires=${cookieExpiry}; path=/';
            document.cookie = cookieEntry;
            return true;
        }

        function setupMeetingTab(name, tabbar, groupId){
            sacoMeetingTab = tabbar.cells(name).attachLayout("1C");
            sacoMeetingTab.cells("a").setWidth(200);
            sacoMeetingTab.cells("a").hideHeader();
            sacoMeetingTab.cells("a").attachURL("<c:url value="NoContext.jsp?moduleIcon=${param.moduleIcon}"/>");
            var saccoMeetingsGridUrl = "<c:url value="meetings/sub_sacco_meetings_grid_data.jsp"/>?groupId="+groupId ;
            if(groupId > 0){

                saccoMeetingWindowGrid = sacoMeetingTab.cells("a").attachGrid();
                saccoMeetingWindowGrid.setHeader("&nbsp;,Creation Time,End Time");
                saccoMeetingWindowGrid.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
                saccoMeetingWindowGrid.setSkin("dhx_skyblue");
                saccoMeetingWindowGrid.setColumnIds("img,creationTime,endTime");
                saccoMeetingWindowGrid.setColTypes("img,ro,ro");
                saccoMeetingWindowGrid.setColSorting("na,date,date");
                saccoMeetingWindowGrid.setInitWidths("50,150,150");
                saccoMeetingWindowGrid.setColAlign("left,left,left");
                saccoMeetingWindowGrid.attachEvent("onRowSelect",function(rowId){
                    loadGroupMeetingDetails(rowId,groupId);
                });
                saccoMeetingWindowGrid.init();
                saccoMeetingWindowGrid.clearAndLoad(saccoMeetingsGridUrl);
            }

        }


        var attendanceGroupMeetingDetails;
        function loadGroupMeetingDetails(meetingId,groupId) {
            //dhxLayoutCenter.cells("c").setText("Hello");
            dhxLayoutCenter.cells("c").attachURL("<c:url value="NoContext.jsp?moduleIcon=${param.moduleIcon}"/>");
            if(groupId > 0){
                attendanceGroupMeetingDetails = dhxLayoutCenter.cells("c").attachLayout("1C");
                attendanceGroupMeetingDetails.cells("a").setText("Group Attendance");
                var saccoMembersGridUrl = "<c:url value="attendance/sub_sacco_group_meeting_attendance_grid_data.jsp"/>?groupId="+ groupId +"&meetingId="+ meetingId ;
                saccoloadGroupMeetingDetailsWindowGrid = attendanceGroupMeetingDetails.cells("a").attachGrid();
                saccoloadGroupMeetingDetailsWindowGrid.setHeader("File,Full Name,NRC,StartTime, EndTime");
                saccoloadGroupMeetingDetailsWindowGrid.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
                saccoloadGroupMeetingDetailsWindowGrid.setSkin("dhx_skyblue");
                saccoloadGroupMeetingDetailsWindowGrid.setColTypes("img,ro,ro,ro,ro");
                saccoloadGroupMeetingDetailsWindowGrid.setColSorting("na,str,str,date,date");
                saccoloadGroupMeetingDetailsWindowGrid.setInitWidths("50,150,150,150,150");
                saccoloadGroupMeetingDetailsWindowGrid.setColAlign("left,left,left,left,left");
                saccoloadGroupMeetingDetailsWindowGrid.attachEvent("onRowSelect",function(rowId){
                });
                saccoloadGroupMeetingDetailsWindowGrid.init();
                saccoloadGroupMeetingDetailsWindowGrid.clearAndLoad(saccoMembersGridUrl);

            }
        }

        function setupMemberTab(name, tabbar, groupId){
            saccoMemberTab = tabbar.cells(name).attachLayout("1C");
            sacoMeetingTab.cells("a").setWidth(650);
            saccoMemberTab.cells("a").hideHeader();
            saccoMemberTab.cells("a").attachURL("<c:url value="NoContext.jsp?moduleIcon=${param.moduleIcon}"/>");

            var saccoMembersGridUrl = "<c:url value="members/sub_sacco_members_grid_data.jsp"/>?groupId="+groupId ;

            if(groupId > 0){
                sacoMemberWindowGrid = saccoMemberTab.cells("a").attachGrid();
                sacoMemberWindowGrid.setHeader("File,First Name,Last Name,NRC,Created");
                sacoMemberWindowGrid.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
                sacoMemberWindowGrid.setSkin("dhx_skyblue");
                sacoMemberWindowGrid.setColumnIds("img,firstName,lastName,nrc,created");
                sacoMemberWindowGrid.setColTypes("img,ro,ro,ro,ro");
                sacoMemberWindowGrid.setColSorting("na,str,str,str,date");
                sacoMemberWindowGrid.setInitWidths("50,150,150,150,180");
                sacoMemberWindowGrid.setColAlign("left,left,left,left,left");
                sacoMemberWindowGrid.attachEvent("onRowSelect",function(rowId){
                    setupSaccoMemberDetailsTabbar(groupId,rowId);
                });
                sacoMemberWindowGrid.init();
                sacoMemberWindowGrid.clearAndLoad(saccoMembersGridUrl)
            }

        }



        /*--------------------------------Cell C Tab----------------------------------*/
        function  setupSaccoMemberDetailsTabbar(memberId, groupId) {
            sacMemberDetailsTabbar = dhxLayoutCenter.cells("c").attachTabbar();
            setupSaccoMemberDetailsTab(sacMemberDetailsTabbar,groupId,memberId);
        }

        function setupSaccoMemberDetailsTab(sacoMemberDetailsTabbar, groupId, memberId){
            sacoMemberDetailsTabbar.addTab("profileTab","Profile","150px");
            sacoMemberDetailsTabbar.addTab(productsTabName,"Products","150px");
            sacoMemberDetailsTabbar.addTab("sharePurchaseTab","Share Purchase","150px");
            sacoMemberDetailsTabbar.addTab("loanRepaymentTab","Loan Repayment","150px");
            sacoMemberDetailsTabbar.addTab("loansIssuedTab","Loans Issued","150px");
            sacoMemberDetailsTabbar.addTab("attendanceTab","Attendance","150px");
            sacoMemberDetailsTabbar.setImagePath("<c:url value="/dhtmlx/dhtmlxTabbar/codebase/imgs/"/>");
            setupProfileTab('profileTab',sacoMemberDetailsTabbar,groupId,memberId);
            setupProductsTab(productsTabName,sacoMemberDetailsTabbar,groupId,memberId);
            setupAttendanceTab('attendanceTab',sacoMemberDetailsTabbar,groupId,memberId);
            setupSharePurchaseTab('sharePurchaseTab',sacoMemberDetailsTabbar,groupId);
            setupLoanRepaymentTab('loanRepaymentTab',sacoMemberDetailsTabbar,groupId);
            setUpLoanIssuedTab('loansIssuedTab',sacoMemberDetailsTabbar,groupId);
            sacoMemberDetailsTabbar.setTabActive('profileTab');
            sacoMemberDetailsTabbar.setTabActive(productsTabName);
            sacoMemberDetailsTabbar.setTabActive('attendanceTab');
            sacoMemberDetailsTabbar.setTabActive('sharePurchaseTab');
            sacoMemberDetailsTabbar.setTabActive('loanRepaymentTab');
            sacoMemberDetailsTabbar.setTabActive('loansIssuedTab');
            setLastViewedSaccoAdminProfileTab(sacoMemberDetailsTabbar);
            sacoMemberDetailsTabbar.attachEvent("onSelect",setActiveTabCookie);
            sacoMemberDetailsTabbar.setTabActive(productsTabName);
        }



        //Get saved cookies and split by specifc name
        function getCookieData( name ) {
            var pairs = document.cookie.split("; "),
                count = pairs.length, parts;
            while ( count-- ) {
                parts = pairs[count].split("=");
                if ( parts[0] === name )
                    return parts[1];
            }
            return false;
        }


        function setLastViewedSaccoAdminProfileTab(tabbar){
            //now let's see what the user was looking at last before we set the active
            var activeTab = getCookieData("LastViewedSaccoAdminProfileTab");
            if(activeTab){
                if(activeTab.indexOf('profileTab')>-1){
                    tabbar.setTabActive('profileTab');
                }else if(activeTab.indexOf(productsTabName)>-1){
                    tabbar.setTabActive(productsTabName);
                }else if(activeTab.indexOf('attendanceTab')>-1){
                    tabbar.setTabActive('attendanceTab');
                }else if(activeTab.indexOf('sharePurchaseTab')>-1){
                    tabbar.setTabActive('sharePurchaseTab');
                }else if(activeTab.indexOf('loanRepaymentTab')>-1){
                    tabbar.setTabActive('loanRepaymentTab');
                }else if(activeTab.indexOf('loansIssuedTab')>-1){
                    tabbar.setTabActive('loansIssuedTab');
                }else{
                    tabbar.setTabActive('profileTab');
                }
            }else{
                tabbar.setTabActive('profileTab');
            }
            return true;
        }

        function setActiveTabCookie(tabId){
            var cookieEntry = 'LastViewedSaccoAdminProfileTab='+tabId+'; expires=${cookieExpiry}; path=/';
            document.cookie = cookieEntry;
            return true;
        }

        function setupProfileTab(name, tabbar,memberId,groupId){
            var dataUrl = "<c:url value="profile/viewMemberDetails.jsp"/>?groupId="+groupId+"&memberId="+memberId;
            viewProfileTab = tabbar.cells(name).attachLayout("1C");
            viewProfileTab.cells("a").hideHeader();
            viewProfileTab.cells("a").attachURL("<c:url value="NoContext.jsp?moduleIcon=${param.moduleIcon}"/>");
            if(groupId > 0){
                viewProfileTab.cells("a").attachURL(dataUrl);
            }


        }

        function setupProductsTab(name, tabbar,groupId){
            productsTab = tabbar.cells(name).attachLayout("1C");
            productsTab.cells("a").hideHeader();
            productsTab.cells("a").attachURL("<c:url value="financial-products/financialProductsGrid.jsp"/>?groupId="+groupId);
        }

        function setupAttendanceTab(name, tabbar,memberId,groupId){
            viewAttendanceTab = tabbar.cells(name).attachLayout("1C");
            viewAttendanceTab.cells("a").hideHeader();
            viewAttendanceTab.cells("a").attachURL("<c:url value="NoContext.jsp?moduleIcon=${param.moduleIcon}"/>");
            var saccoMembersGridUrl = "<c:url value="attendance/sub_sacco_attendance_grid_data.jsp"/>?groupId="+groupId+"&memberId="+memberId ;

            if(groupId > 0){
                saccoAttendanceWindowGrid = viewAttendanceTab.cells("a").attachGrid();
                saccoAttendanceWindowGrid.setHeader("File,Full Name,NRC,StartTime, EndTime");
                saccoAttendanceWindowGrid.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
                saccoAttendanceWindowGrid.setSkin("dhx_skyblue");
                saccoAttendanceWindowGrid.setColTypes("img,ro,ro,ro,ro");
                saccoAttendanceWindowGrid.setColSorting("na,str,str,date,date");
                saccoAttendanceWindowGrid.setInitWidths("50,150,150,150,150");
                saccoAttendanceWindowGrid.setColAlign("left,left,left,left,left");
                saccoAttendanceWindowGrid.attachEvent("onRowSelect",function(rowId){
                });
                saccoAttendanceWindowGrid.init();
                saccoAttendanceWindowGrid.clearAndLoad(saccoMembersGridUrl)
            }

        }


        function setupSharePurchaseTab(name, tabbar, beneficiaryId) {
            viewSharePurchaseTab = tabbar.cells(name).attachLayout("1C");
            viewSharePurchaseTab.cells("a").hideHeader();
            viewSharePurchaseTab.cells("a").attachURL("<c:url value="NoContext.jsp?moduleIcon=${param.moduleIcon}"/>");

            var sharePurchaseTabDataGridUrl = "<c:url value="share-purchase/sub_sacco_sharepurchase_grid_data.jsp"/>?beneficiaryId="+beneficiaryId ;

            if(beneficiaryId > 0){
                saccoSharePurchaseWindowGrid = viewSharePurchaseTab.cells("a").attachGrid();
                saccoSharePurchaseWindowGrid.setHeader("File,Full Name,Share Value,Share,Created");
                saccoSharePurchaseWindowGrid.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
                saccoSharePurchaseWindowGrid.setSkin("dhx_skyblue");
                saccoSharePurchaseWindowGrid.setColTypes("img,ro,ro,ro,ro");
                saccoSharePurchaseWindowGrid.setColSorting("na,str,str,str,date");
                saccoSharePurchaseWindowGrid.setInitWidths("50,150,150,150,150");
                saccoSharePurchaseWindowGrid.setColAlign("center,left,left,left,left");
                saccoSharePurchaseWindowGrid.init();
                saccoSharePurchaseWindowGrid.clearAndLoad(sharePurchaseTabDataGridUrl);
            }
        }

        function setupLoanRepaymentTab(name, tabbar, beneficiaryId){
            viewLoanRepaymentTab = tabbar.cells(name).attachLayout("1C");
            viewLoanRepaymentTab.cells("a").hideHeader();
            viewLoanRepaymentTab.cells("a").attachURL("<c:url value="NoContext.jsp?moduleIcon=${param.moduleIcon}"/>");

            var loanRepaymentTabDataGridUrl = "<c:url value="loan-repayments/sub_sacco_loanrepayment_grid_data.jsp"/>?beneficiaryId="+beneficiaryId ;

            if(beneficiaryId > 0){
                saccoLoanRepaymentWindowGrid = viewLoanRepaymentTab.cells("a").attachGrid();
                saccoLoanRepaymentWindowGrid.setHeader("Status,Full Name,Loan Type,Amount,Interest,Duration,Repayment Date,Created");
                saccoLoanRepaymentWindowGrid.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
                saccoLoanRepaymentWindowGrid.setColTypes("img,ro,ro,ro,ro,ro,ro,ro");
                saccoLoanRepaymentWindowGrid.setColSorting("na,str,str,str,str,str,date,date");
                saccoLoanRepaymentWindowGrid.setInitWidths("50,150,150,150,150,150,150,150");
                saccoLoanRepaymentWindowGrid.setColAlign("center,left,left,left,left,left,left,left");
                saccoLoanRepaymentWindowGrid.attachEvent("onRowSelect",function(rowId){
                    //alert("Row with id="+rowId+" was selected");
                });
                saccoLoanRepaymentWindowGrid.init();
                saccoLoanRepaymentWindowGrid.clearAndLoad(loanRepaymentTabDataGridUrl);
            }

        }

        function setUpLoanIssuedTab(name, tabbar, beneficiaryId){
            viewLoansIssuedTab = tabbar.cells(name).attachLayout("1C");
            viewLoansIssuedTab.cells("a").hideHeader();
            viewLoansIssuedTab.cells("a").attachURL("<c:url value="NoContext.jsp?moduleIcon=${param.moduleIcon}"/>");

            var loanRepaymentTabDataGridUrl = "<c:url value="loan-repayments/sub_sacco_loanrepayment_grid_data.jsp"/>?beneficiaryId="+beneficiaryId ;

            if(beneficiaryId > 0){
                saccoLoanIssuedWindowGrid = viewLoansIssuedTab.cells("a").attachGrid();
                saccoLoanIssuedWindowGrid.setHeader("Status,Full Name,Loan Type,Amount,Interest,Duration,Created");
                saccoLoanIssuedWindowGrid.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
                saccoLoanIssuedWindowGrid.setColTypes("img,ro,ro,ro,ro,ro,ro");
                saccoLoanIssuedWindowGrid.setColSorting("na,str,str,str,str,str,date");
                saccoLoanIssuedWindowGrid.setInitWidths("50,150,150,150,150,150,150");
                saccoLoanIssuedWindowGrid.setColAlign("center,left,left,left,left,left,left");
                saccoLoanIssuedWindowGrid.attachEvent("onRowSelect",function(rowId){

                });
                saccoLoanIssuedWindowGrid.init();
                saccoLoanIssuedWindowGrid.clearAndLoad(loanRepaymentTabDataGridUrl);
            }
        }
        /*--------------------------------End Cell D Tab----------------------------------*/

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
            toolbar.setItemToolTip('btnAdd', 'Add a new group');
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
                    loadAddSaccoGroupForm();

                }
                    break;

                case 'btnRefresh' : {
                    refreshModule();
                }
                    break;

                case 'btnClose' : {
                    setupLayout();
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

        function refreshModule(){
            setupLayout();
            loadNoContext();
        }

        function loadAddSaccoGroupForm() {
            dhxLayoutCenter.cells("c").attachURL("<c:url value="createSaccoGroupForm.jsp"/>");
        }

    </script>

<body onload="setupLayout();"></body>
</html>