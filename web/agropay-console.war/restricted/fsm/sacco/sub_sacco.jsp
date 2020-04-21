<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<html>
<head>
    <title>SACO</title>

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
        var sacoMeetingAndMemberTabbar,sacoAttendanceWindowGrid,sacoMemberWindowGrid,sacoloadGroupMeetingDetailsWindowGrid,sacoLoanIssuedWindowGrid,sacoLoanRepaymentWindowGrid,sacoSharePurchaseWindowGrid, sacoMeetingWindowGrid,sacoMeetingTab,sacoMemberTab;
        var sacoGroupWindowGridView,sacoMemberDetailsTabbar,viewProfileTab,viewAttendanceTab,viewSharePurchaseTab,viewLoanRepaymentTab,viewLoansIssuedTab;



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
            sacoGroupWindowGridView = dhxLayoutCenter.cells("a").attachGrid();
            sacoGroupWindowGridView.setHeader("Status,Saving Group");
            sacoGroupWindowGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
            sacoGroupWindowGridView.setSkin("dhx_skyblue");
            sacoGroupWindowGridView.setColTypes("img,ro");
            sacoGroupWindowGridView.setColSorting("na,str");
            sacoGroupWindowGridView.setInitWidths("50,150");
            sacoGroupWindowGridView.setColAlign("center,left");
            sacoGroupWindowGridView.attachEvent("onRowSelect", doOnRowSelected);
            sacoGroupWindowGridView.attachEvent("onXLS", dataLoadingStarted);
            sacoGroupWindowGridView.attachEvent("onXLE", dataLoadingEnded);
            sacoGroupWindowGridView.init();
            sacoGroupWindowGridView.clearAndLoad(getGroupGridUrl);
        }

        function dataLoadingStarted(grid_obj) {
            //parent.districtLayoutProgressOn();
        }

        function dataLoadingEnded(grid_obj) {
            //parent.districtLayoutProgressOff();
        }

        function doOnRowSelected(rowId, cellInd) {
            setupSaccoMeetingAndMemberTabbar(rowId);
        }








        function setupSaccoMeetingAndMemberTabbar(groupId) {
            sacoMeetingAndMemberTabbar = dhxLayoutCenter.cells("b").attachTabbar();
            dhxLayoutCenter.cells("b").setWidth(650);
            setupSaccoMeetingAndMemberTab(sacoMeetingAndMemberTabbar,groupId);
        }



        function setupSaccoMeetingAndMemberTab(sacoMeetingAndMemberTabbar, groupId)
        {
            sacoMeetingAndMemberTabbar.addTab("viewMeetingTab","Meeting","150px");
            sacoMeetingAndMemberTabbar.addTab("viewMemberTab","Member","150px");
            sacoMeetingAndMemberTabbar.setImagePath("<c:url value="/dhtmlx/dhtmlxTabbar/codebase/imgs/"/>");
            setupMeetingTab('viewMeetingTab',sacoMeetingAndMemberTabbar,groupId);
            setupMemberTab('viewMemberTab',sacoMeetingAndMemberTabbar,groupId);
            sacoMeetingAndMemberTabbar.setTabActive('viewMeetingTab');
            sacoMeetingAndMemberTabbar.setTabActive('viewMemberTab');
            setLastViewedAdminMemberAndMeetingProfileTab(sacoMeetingAndMemberTabbar);
            sacoMeetingAndMemberTabbar.attachEvent("onSelect",setActiveTabCookieMemberAndMeeting);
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

            var sacoMeetingsGridUrl = "<c:url value="meetings/sub_sacco_meetings_grid_data.jsp"/>?groupId="+groupId ;


            if(groupId > 0){

                sacoMeetingWindowGrid = sacoMeetingTab.cells("a").attachGrid();
                sacoMeetingWindowGrid.setHeader("&nbsp;,Creation Time,End Time");
                sacoMeetingWindowGrid.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
                sacoMeetingWindowGrid.setSkin("dhx_skyblue");
                sacoMeetingWindowGrid.setColumnIds("img,creationTime,endTime");
                sacoMeetingWindowGrid.setColTypes("img,ro,ro");
                sacoMeetingWindowGrid.setColSorting("na,date,date");
                sacoMeetingWindowGrid.setInitWidths("50,150,150");
                sacoMeetingWindowGrid.setColAlign("left,left,left");
                sacoMeetingWindowGrid.attachEvent("onRowSelect",function(rowId){
                    loadGroupMeetingDetails(rowId,groupId);
                });
                sacoMeetingWindowGrid.init();
                sacoMeetingWindowGrid.clearAndLoad(sacoMeetingsGridUrl);
            }

        }


        var attendanceGroupMeetingDetails;
        function loadGroupMeetingDetails(meetingId,groupId) {
            //dhxLayoutCenter.cells("c").setText("Hello");
            dhxLayoutCenter.cells("c").attachURL("<c:url value="NoContext.jsp?moduleIcon=${param.moduleIcon}"/>");
            if(groupId > 0){
                attendanceGroupMeetingDetails = dhxLayoutCenter.cells("c").attachLayout("1C");
                attendanceGroupMeetingDetails.cells("a").setText("Group Attendance");
                var sacoMembersGridUrl = "<c:url value="attendance/sub_sacco_group_meeting_attendance_grid_data.jsp"/>?groupId="+ groupId +"&meetingId="+ meetingId ;
                sacoloadGroupMeetingDetailsWindowGrid = attendanceGroupMeetingDetails.cells("a").attachGrid();
                sacoloadGroupMeetingDetailsWindowGrid.setHeader("File,Full Name,NRC,StartTime, EndTime");
                sacoloadGroupMeetingDetailsWindowGrid.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
                sacoloadGroupMeetingDetailsWindowGrid.setSkin("dhx_skyblue");
                sacoloadGroupMeetingDetailsWindowGrid.setColTypes("img,ro,ro,ro,ro");
                sacoloadGroupMeetingDetailsWindowGrid.setColSorting("na,str,str,date,date");
                sacoloadGroupMeetingDetailsWindowGrid.setInitWidths("50,150,150,150,150");
                sacoloadGroupMeetingDetailsWindowGrid.setColAlign("left,left,left,left,left");
                sacoloadGroupMeetingDetailsWindowGrid.attachEvent("onRowSelect",function(rowId){
                });
                sacoloadGroupMeetingDetailsWindowGrid.init();
                sacoloadGroupMeetingDetailsWindowGrid.clearAndLoad(sacoMembersGridUrl);

            }
        }




        function setupMemberTab(name, tabbar, groupId){
            sacoMemberTab = tabbar.cells(name).attachLayout("1C");
            sacoMeetingTab.cells("a").setWidth(650);
            sacoMemberTab.cells("a").hideHeader();
            sacoMemberTab.cells("a").attachURL("<c:url value="NoContext.jsp?moduleIcon=${param.moduleIcon}"/>");

            var sacoMembersGridUrl = "<c:url value="members/sub_sacco_members_grid_data.jsp"/>?groupId="+groupId ;

            if(groupId > 0){
                sacoMemberWindowGrid = sacoMemberTab.cells("a").attachGrid();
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
                sacoMemberWindowGrid.clearAndLoad(sacoMembersGridUrl)
            }

        }



        /*--------------------------------Cell C Tab----------------------------------*/
        function  setupSaccoMemberDetailsTabbar(memberId, groupId) {
            sacoMemberDetailsTabbar = dhxLayoutCenter.cells("c").attachTabbar();
            setupSaccoMemberDetailsTab(sacoMemberDetailsTabbar,groupId,memberId);
        }

        function setupSaccoMemberDetailsTab(sacoMemberDetailsTabbar, groupId, memberId){
            sacoMemberDetailsTabbar.addTab("profileTab","Profile","150px");
            sacoMemberDetailsTabbar.addTab("sharePurchaseTab","Share Purchase","150px");
            sacoMemberDetailsTabbar.addTab("loanRepaymentTab","Loan Repayment","150px");
            sacoMemberDetailsTabbar.addTab("loansIssuedTab","Loans Issued","150px");
            sacoMemberDetailsTabbar.addTab("attendanceTab","Attendance","150px");
            sacoMemberDetailsTabbar.setImagePath("<c:url value="/dhtmlx/dhtmlxTabbar/codebase/imgs/"/>");
            setupProfileTab('profileTab',sacoMemberDetailsTabbar,groupId,memberId);
            setupAttendanceTab('attendanceTab',sacoMemberDetailsTabbar,groupId,memberId);
            setupSharePurchaseTab('sharePurchaseTab',sacoMemberDetailsTabbar,groupId);
            setupLoanRepaymentTab('loanRepaymentTab',sacoMemberDetailsTabbar,groupId);
            setUpLoanIssuedTab('loansIssuedTab',sacoMemberDetailsTabbar,groupId);
            sacoMemberDetailsTabbar.setTabActive('profileTab');
            sacoMemberDetailsTabbar.setTabActive('attendanceTab');
            sacoMemberDetailsTabbar.setTabActive('sharePurchaseTab');
            sacoMemberDetailsTabbar.setTabActive('loanRepaymentTab');
            sacoMemberDetailsTabbar.setTabActive('loansIssuedTab');
            setLastViewedSacoAdminProfileTab(sacoMemberDetailsTabbar);
            sacoMemberDetailsTabbar.attachEvent("onSelect",setActiveTabCookie);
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


        function setLastViewedSacoAdminProfileTab(tabbar){
            //now let's see what the user was looking at last before we set the active
            var activeTab = getCookieData("LastViewedSacoAdminProfileTab");
            if(activeTab){
                if(activeTab.indexOf('profileTab')>-1){
                    tabbar.setTabActive('profileTab');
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
            var cookieEntry = 'LastViewedSacoAdminProfileTab='+tabId+'; expires=${cookieExpiry}; path=/';
            document.cookie = cookieEntry;
            return true;
        }




        function setupProfileTab(name, tabbar,memberId,groupId){
            //alert("group"+groupId+"|"+"member"+memberId);
            var dataUrl = "<c:url value="profile/viewMemberDetails.jsp"/>?groupId="+groupId+"&memberId="+memberId;
            viewProfileTab = tabbar.cells(name).attachLayout("1C");
            viewProfileTab.cells("a").hideHeader();
            viewProfileTab.cells("a").attachURL("<c:url value="NoContext.jsp?moduleIcon=${param.moduleIcon}"/>");
            if(groupId > 0){
                viewProfileTab.cells("a").attachURL(dataUrl);
            }


        }

        function setupAttendanceTab(name, tabbar,memberId,groupId){
            viewAttendanceTab = tabbar.cells(name).attachLayout("1C");
            viewAttendanceTab.cells("a").hideHeader();
            viewAttendanceTab.cells("a").attachURL("<c:url value="NoContext.jsp?moduleIcon=${param.moduleIcon}"/>");
            var sacoMembersGridUrl = "<c:url value="attendance/sub_sacco_attendance_grid_data.jsp"/>?groupId="+groupId+"&memberId="+memberId ;

            if(groupId > 0){
                sacoAttendanceWindowGrid = viewAttendanceTab.cells("a").attachGrid();
                sacoAttendanceWindowGrid.setHeader("File,Full Name,NRC,StartTime, EndTime");
                sacoAttendanceWindowGrid.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
                sacoAttendanceWindowGrid.setSkin("dhx_skyblue");
                sacoAttendanceWindowGrid.setColTypes("img,ro,ro,ro,ro");
                sacoAttendanceWindowGrid.setColSorting("na,str,str,date,date");
                sacoAttendanceWindowGrid.setInitWidths("50,150,150,150,150");
                sacoAttendanceWindowGrid.setColAlign("left,left,left,left,left");
                sacoAttendanceWindowGrid.attachEvent("onRowSelect",function(rowId){
                });
                sacoAttendanceWindowGrid.init();
                sacoAttendanceWindowGrid.clearAndLoad(sacoMembersGridUrl)
            }

        }


        function setupSharePurchaseTab(name, tabbar, beneficiaryId) {
            viewSharePurchaseTab = tabbar.cells(name).attachLayout("1C");
            viewSharePurchaseTab.cells("a").hideHeader();
            viewSharePurchaseTab.cells("a").attachURL("<c:url value="NoContext.jsp?moduleIcon=${param.moduleIcon}"/>");

            var sharePurchaseTabDataGridUrl = "<c:url value="share-purchase/sub_sacco_sharepurchase_grid_data.jsp"/>?beneficiaryId="+beneficiaryId ;

            if(beneficiaryId > 0){
                sacoSharePurchaseWindowGrid = viewSharePurchaseTab.cells("a").attachGrid();
                sacoSharePurchaseWindowGrid.setHeader("File,Full Name,Share Value,Share,Created");
                sacoSharePurchaseWindowGrid.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
                sacoSharePurchaseWindowGrid.setSkin("dhx_skyblue");
                sacoSharePurchaseWindowGrid.setColTypes("img,ro,ro,ro,ro");
                sacoSharePurchaseWindowGrid.setColSorting("na,str,str,str,date");
                sacoSharePurchaseWindowGrid.setInitWidths("50,150,150,150,150");
                sacoSharePurchaseWindowGrid.setColAlign("center,left,left,left,left");
                sacoSharePurchaseWindowGrid.init();
                sacoSharePurchaseWindowGrid.clearAndLoad(sharePurchaseTabDataGridUrl);
            }



        }



        function setupLoanRepaymentTab(name, tabbar, beneficiaryId){
            viewLoanRepaymentTab = tabbar.cells(name).attachLayout("1C");
            viewLoanRepaymentTab.cells("a").hideHeader();
            viewLoanRepaymentTab.cells("a").attachURL("<c:url value="NoContext.jsp?moduleIcon=${param.moduleIcon}"/>");

            var loanRepaymentTabDataGridUrl = "<c:url value="loan-repayments/sub_sacco_loanrepayment_grid_data.jsp"/>?beneficiaryId="+beneficiaryId ;

            if(beneficiaryId > 0){
                sacoLoanRepaymentWindowGrid = viewLoanRepaymentTab.cells("a").attachGrid();
                sacoLoanRepaymentWindowGrid.setHeader("Status,Full Name,Loan Type,Amount,Interest,Duration,Repayment Date,Created");
                sacoLoanRepaymentWindowGrid.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
                sacoLoanRepaymentWindowGrid.setColTypes("img,ro,ro,ro,ro,ro,ro,ro");
                sacoLoanRepaymentWindowGrid.setColSorting("na,str,str,str,str,str,date,date");
                sacoLoanRepaymentWindowGrid.setInitWidths("50,150,150,150,150,150,150,150");
                sacoLoanRepaymentWindowGrid.setColAlign("center,left,left,left,left,left,left,left");
                sacoLoanRepaymentWindowGrid.attachEvent("onRowSelect",function(rowId){
                    //alert("Row with id="+rowId+" was selected");
                });
                sacoLoanRepaymentWindowGrid.init();
                sacoLoanRepaymentWindowGrid.clearAndLoad(loanRepaymentTabDataGridUrl);
            }

        }

        function setUpLoanIssuedTab(name, tabbar, beneficiaryId){
            viewLoansIssuedTab = tabbar.cells(name).attachLayout("1C");
            viewLoansIssuedTab.cells("a").hideHeader();
            viewLoansIssuedTab.cells("a").attachURL("<c:url value="NoContext.jsp?moduleIcon=${param.moduleIcon}"/>");

            var loanRepaymentTabDataGridUrl = "<c:url value="loan-repayments/sub_sacco_loanrepayment_grid_data.jsp"/>?beneficiaryId="+beneficiaryId ;

            if(beneficiaryId > 0){
                sacoLoanIssuedWindowGrid = viewLoansIssuedTab.cells("a").attachGrid();
                sacoLoanIssuedWindowGrid.setHeader("Status,Full Name,Loan Type,Amount,Interest,Duration,Created");
                sacoLoanIssuedWindowGrid.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
                sacoLoanIssuedWindowGrid.setColTypes("img,ro,ro,ro,ro,ro,ro");
                sacoLoanIssuedWindowGrid.setColSorting("na,str,str,str,str,str,date");
                sacoLoanIssuedWindowGrid.setInitWidths("50,150,150,150,150,150,150");
                sacoLoanIssuedWindowGrid.setColAlign("center,left,left,left,left,left,left");
                sacoLoanIssuedWindowGrid.attachEvent("onRowSelect",function(rowId){
                    //alert("Row with id="+rowId+" was selected");
                });
                sacoLoanIssuedWindowGrid.init();
                sacoLoanIssuedWindowGrid.clearAndLoad(loanRepaymentTabDataGridUrl);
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