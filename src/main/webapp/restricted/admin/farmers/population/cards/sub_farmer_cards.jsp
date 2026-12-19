<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>


<html>
<head><title>Farmer Cards</title></head>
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
<script type="text/javascript">

    var dhxModuleLayout, dhxLayoutCenter;
    var dhxToolbar;
    var dhtmlxWin;
    var searchField;
    var gridUrl = '<c:url value="sub_farmer_cards_grid.jsp?farmerId=${param.farmerId}"/>';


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
        dhxModuleLayout.cells("a").hideHeader();
        dhxToolbar = dhxModuleLayout.cells("a").attachToolbar();
        setupToolBar(dhxToolbar);
        dhxLayoutCenter = dhxModuleLayout.cells("a").attachLayout("1C");
        setupModuleContentPane(dhxLayoutCenter);

        /**
         * Load cards grid
         */
        loadCardsGrid();
        return true;
    }

    function setupModuleContentPane(layout) {
        layout.cells("a").hideHeader();

    }


    function loadCardsGrid() {
        searchField = (searchField != null) ? searchField : "";
        dhxLayoutCenter.cells("a").showHeader();
        dhxLayoutCenter.cells("a").setText(" Issued Cards");
        var url = gridUrl + "&searchField=" + searchField;
        dhxLayoutCenter.cells("a").attachURL(url);
    }

    function setupToolBar(toolbar) {

        toolbar.setIconsPath("<c:url value="/images/icons/" />");
        toolbar.setSkin('dhx_skyblue');
        toolbar.addButton('btnSearch', 1, "", "view.png", "view.png");
        toolbar.disableItem("btnSearch");

        toolbar.addInput("searchText", 4, "", 200);
        toolbar.setItemToolTip('btnSearch', 'Search for a card');
        toolbar.setItemToolTip('searchText', 'Type in search value and hit enter');
        toolbar.addSeparator("sep", 5);

        toolbar.addButton('btnDelete', 6, "Delete Invalid", "delete.gif", "delete.gif");
        toolbar.setItemToolTip('btnDelete', 'Delete invalid cards');

        toolbar.addSeparator("sep2", 7);
        toolbar.addButton('btnRefresh', 8, "Refresh", "refresh.png", "refresh.png");
        toolbar.setItemToolTip('btnRefresh', 'Refresh the cards list');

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
            searchCards(searchValue);
        }
    }

    /**
     *
     * @param searchValue
     */
    function searchCards(searchValue) {
        searchValue = (searchValue != null) ? searchValue : "";

        var url = gridUrl + "?searchField=" + searchValue;
        dhxLayoutCenter.cells("a").attachURL(url);
    }


    function onButtonClick(buttonId) {

        switch (buttonId) {

            case 'btnDelete' : {
                deleteInvalidCards();
            }
                break;

            case 'btnRefresh' : {
                loadCardsGrid();
            }
                break;

            case 'btnClose' : {
                // Close functionality
            }
                break;
            default:
                break;
        }
    }

    function deleteInvalidCards(){
        if (confirm('Delete ALL invalid Virtual Cards for this farmer?')) {
            moduleProgressOn();
            var url = "<c:url value="actionDeleteInvalidCards.jsp"/>?beneficiaryId=${param.farmerId}";
            var ajaxRequest = GetBrowserXMLHttpRequest();
            ajaxRequest.onreadystatechange = function () {
                if (ajaxRequest.readyState === 4) {
                    moduleProgressOff();
                    var response = ajaxRequest.responseText;
                    response = response.trim();
                    var resultList = response.split('|');
                    if (resultList.length > 1) {
                        var code = resultList[0];
                        if (code === '0') {
                            loadCardsGrid();
                        } else {
                            alert(resultList[1]);
                        }
                    }
                }
            };
            ajaxRequest.open("GET", url, true);
            ajaxRequest.send(null);
        }
    }

    function GetBrowserXMLHttpRequest() {
        var xmlHttp = null;
        if (window.XMLHttpRequest) {
            xmlHttp = new XMLHttpRequest();
        } else if (window.ActiveXObject) {
            xmlHttp = new ActiveXObject("Microsoft.XMLHTTP");
        }
        return xmlHttp;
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
        dhxLayoutCenter.cells("a").progressOn();
    }

    function childProgressOff() {
        dhxLayoutCenter.cells("a").progressOff();
    }

</script>

<body onload="setupLayout();"></body>
</html>
