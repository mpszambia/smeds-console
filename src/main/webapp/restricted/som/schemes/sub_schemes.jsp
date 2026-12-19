<%@ page import="com.ads.agropay.persistence.security.views.Role" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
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
<%

    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    Role currentRole = currentUser.getRole();
    boolean globalQuery = true;
    String company = "";
   /* if (currentRole.getRoleType() == RoleType.ADMIN) {
        globalQuery = true;
    }else{
        company = currentUser.getLocation().getParentOrganizationName();
    }*/
    pageContext.setAttribute("globalQuery",globalQuery);
    pageContext.setAttribute("company",company);
%>


<html>
<head><title>Simple jsp page</title></head>
<script src="<c:url value ="https://code.jquery.com/jquery-3.2.1.min.js"/>"></script>
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.css"/>">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlx.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/layout/codebase/skins/dhtmlxlayout_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/windows/codebase/skins/dhtmlxwindows_dhx_skyblue.css"/>">

<script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>

<script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.js"/>"></script>

<script type="text/javascript">

    var dhxModuleLayout, dhxLayoutCenter;
    var dhxToolbar, dhxFilterToolbar;
    var dhtmlxWin;
    var searchField;
    var filterText = "*";
    var stateMap;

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
        dhxLayoutCenter = dhxModuleLayout.cells("a").attachLayout("1C");
        setupModuleContentPane(dhxLayoutCenter);
        loadSubSchemeGrid();
        return true;
    }

    function setupModuleContentPane(layout) {
        // var height = screen.availHeight * 0.15;
        // layout.cells("a").hideHeader();
        // layout.cells("b").hideHeader();
        // layout.cells("a").setHeight(height);
        layout.cells("a").attachURL("<c:url value="NoContext.jsp?moduleIcon=${param.moduleIcon}"/>");

    }

    function loadNoContext() {
        dhxLayoutCenter.cells("b").attachURL("<c:url value="NoContext.jsp?moduleIcon=${param.moduleIcon}"/>");
        //setFilterMode();
    }

    function loadSubSchemeGrid() {
        searchField = (searchField != null) ? searchField : "";
        dhxLayoutCenter.cells("a").hideHeader();
        dhxLayoutCenter.cells("a").setHeight(40);
        dhxLayoutCenter.cells("a").setText("Registered Schemes");
        dhxLayoutCenter.cells("a").attachURL("<c:url value="NoContext.jsp?moduleIcon=${param.moduleIcon}"/>");
    }





    function setupToolBar(toolbar) {
     //gets json response from sql query file
     $.getJSON("<c:url value ="data/sub_schemes_list_jsondata.jsp"/>", function (opts) {

        toolbar.setIconsPath("<c:url value="/images/icons/" />");
        toolbar.setSkin('dhx_skyblue');
        toolbar.addButton('btnSearch', 1, "", "view.png", "view.png");
        toolbar.disableItem("btnSearch");

        toolbar.addButtonSelect('btnSelect', 2, "        - Select Scheme -       ", opts, null, null);
        toolbar.addButton('btnLabel', 3, "( -Schemes- )", null, null);
        toolbar.disableItem('btnLabel');

        toolbar.addButton('btnRefresh', 8, "Refresh", "refresh.png", "refresh.png");
        toolbar.setItemToolTip('btnRefresh', 'Refresh the schemes');
        toolbar.attachEvent("onClick", function(id) {
            displaySchemeDetails(id);
            findselectedsheme(id);
        });
         toolbar.attachEvent("onClick", onButtonClick);
         toolbar.attachEvent("onEnter", handleEnter);


     });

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
     * @param findselected scheme
     */
    function findselectedsheme(id) {
        $.getJSON("<c:url value ="data/sub_schemes_list_jsondata.jsp"/>", function (opts) {

        for (var i = 0; i < opts.length; i++){
            // look for the entry with a matching `id` value
            if (opts[i].id == id){
                // we found it
                dhxToolbar.setItemText('btnLabel', "( " + opts[i].text + " )");
            }
        }


        });
    }




    function onButtonClick(buttonId) {
        switch (buttonId) {

            case 'btnRefresh' : {
                loadSubSchemeGrid();
                setFilterMode();
                loadNoContext();

            }
                break;
            case 'btnClose' : {
                loadNoContext();
            }
                break;
            case 'btnSelect' : {
                loadSubSchemeGrid();
                loadNoContext();
            }
                break;
            default: {
                filterText = buttonId;
                var searchValue = dhxToolbar.getValue("searchText");
                searchSchemes(searchValue);
            }
                break;
        }
    }

    function displaySchemeDetails(schemeId) {
        var query = "<c:url value="viewSchemeManagementDetails.jsp"/>?moduleIcon=${param.moduleIcon}&schemeId="+schemeId;
        dhxLayoutCenter.cells("a").attachURL(query);
    }

    function setFilterMode() {
        var text = "-Schemes-";
        dhxToolbar.setItemText('btnLabel', "( " + text + " )");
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

    function reloadOrderGrid(params) {


    }
</script>
<body onload="setupLayout();">
</body>
</html>