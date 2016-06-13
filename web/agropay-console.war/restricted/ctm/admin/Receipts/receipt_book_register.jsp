<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Apr 19, 2012
  Time: 1:06:20 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="util" uri="mps-util" %>
<util:noCache/>
<html>
<head><title>Receipt Book Register</title>
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlx.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/layout/codebase/skins/dhtmlxlayout_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/windows/codebase/skins/dhtmlxwindows_dhx_skyblue.css"/>">

    <script src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
    <script src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.js"/>"></script>
    <script src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>

    <script src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>
    <script src="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.js"/>"></script>

    <script type="text/javascript">
        var dhxModuleLayout, dhxMainLayout;
        var dhxToolbar;
        var searchValue = "";

        function setupLayout() {
            setupInnerLayout();
        }

        function setupInnerLayout() {

            dhxMainLayout = new dhtmlXLayoutObject(document.body, "1C");
            dhxMainLayout.cells("a").hideHeader();

            dhxToolbar = dhxMainLayout.cells("a").attachToolbar();
            setupToolBar(dhxToolbar);

            dhxModuleLayout = dhxMainLayout.cells("a").attachLayout("2U");
            dhxModuleLayout.cells("a").hideHeader();
            dhxModuleLayout.cells("b").hideHeader();

            setupModuleContentPane(dhxModuleLayout);
            loadSubListGrid();
        }

        function setupModuleContentPane(layout) {
            layout.cells("a").hideHeader();
            layout.cells("b").hideHeader();
            layout.cells("a").setWidth(260);

            var noContextUrl = '<c:url value="NoContext.jsp"/> ';
            layout.cells("b").attachURL(noContextUrl);
        }

        function setupToolBar(toolbar) {

            toolbar.setIconsPath("<c:url value="/images/icons/" />");
            toolbar.setSkin('dhx_skyblue');

            toolbar.addButton('btnSearch', 1, "", "view.png", "view.png");
            toolbar.disableItem("btnSearch");
            toolbar.setItemToolTip('btnSearch', 'Search for a receipt book');

            toolbar.addInput("searchText", 2, "", 200);
            toolbar.setItemToolTip('searchText', 'Type in search value and hit enter');

            toolbar.addSeparator("sep", 3);
            toolbar.addButton('btnNewBook', 62, "New Book", "book_blue_new.png", "book_blue_new.png");
            toolbar.setItemToolTip('btnNewBook', 'Create a new recipt book');
            toolbar.addSeparator("sep3", 7);
            toolbar.addButton('btnRefresh', 8, "Refresh", "refresh.png", "refresh.png");
            toolbar.setItemToolTip('btnRefresh', 'Refresh the display');
            toolbar.addSeparator("sep5", 9);

            toolbar.addButton('btnClose', 10, "Close", "button_close.gif", "button_cancel.gif");
            toolbar.setItemToolTip('btnClose', 'Close');
            toolbar.disableItem('btnClose');

            toolbar.attachEvent("onClick", onButtonClick);
            toolbar.attachEvent("onEnter", handleEnter);

            return true;
        }

        function onButtonClick(buttonId) {
            if (buttonId == 'btnRefresh') {
                loadSubListGrid();
            }
            else if (buttonId == 'btnNewBook') {

                loadBookCreationForm();
            }
            else if (buttonId == 'btnClose') {

                loadNoContext();
                dhxToolbar.disableItem('btnClose');
            }

        }

        function handleEnter(itemId) {
            if (itemId == 'searchText') {
                searchValue = dhxToolbar.getValue(itemId);
                loadSubListGrid();
            }
        }

        function loadBookCreationForm() {
            var url = '<c:url value="ReceiptBookForm.jsp"/>?action=new';
            dhxModuleLayout.cells("b").attachURL(url);
        }

        function displayReceiptBook(bookId) {
            dhxToolbar.enableItem('btnClose');
            var url = '<c:url value="ReceiptBookForm.jsp"/>?action=edit&bookId=' + bookId;
            dhxModuleLayout.cells("b").attachURL(url);
        }

        function loadSubListGrid() {

            dhxModuleLayout.cells("a").setText("Receipt Books");
            dhxModuleLayout.cells("a").showHeader();

            var gridUrl = '<c:url value="ReceiptBookGrid.jsp"/>?searchValue=' + searchValue;
            dhxModuleLayout.cells("a").attachURL(gridUrl);
        }

        function loadNoContext() {
            var noContextUrl = '<c:url value="NoContext.jsp"/> ';
            dhxModuleLayout.cells("b").attachURL(noContextUrl);
        }


    </script>

</head>
<body onload="setupLayout();">


</body>
</html>