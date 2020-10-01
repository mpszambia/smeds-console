<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.views.Beneficiary" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<%
    SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yy HH:mm:ss");
    String beneficiaryId = request.getParameter("beneficiaryId");
    Beneficiary beneficiary = ConsoleApplicationCore.getInstance().getBeneficiaryResource().getFarmerById(Long.valueOf(beneficiaryId)).getPayload();
    pageContext.setAttribute("beneficiary",beneficiary);

%>

<head>
    <title>No Context</title>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlx.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/layout/codebase/skins/dhtmlxlayout_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/windows/codebase/skins/dhtmlxwindows_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlxDataView/codebase/dhtmlxdataview.css"/>">


    <script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcommon.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcontainer.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlxDataView/codebase/dhtmlxdataview.js"/>"></script>

    <script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>

    <style>

        body {
            color:#000000;
            font-family:Tahoma;
            font-size:8pt;
        }

        div#data_container {
            border: 1px solid #A4BED4;
            background-color:white;
            width:750px;
            height:540px;
            position: relative;
        }

        div#navigation {
            border-bottom: 1px solid #A4BED4;
            height: 20px;
            width: 710px;
            padding: 10px;
            padding-left: 30px;
            background-image:url('<c:url value="/images/sky_blue_grid.png"/>');
        }

        div#content {
            height: 480px;
            width: 750px;
        }

        div#books_list {
            width: 436px;
            height: 499px;
            float: left;
        }

        div#books_list_cont {
            height: 100%;
            width: 100%;
        }

        div#books_selected {
            width: 313px;
            height: 499px;
            float: left;
            border-left: 1px solid #A4BED4;
        }

        div#books_selected_cont {
            width: 100%;
            height: 460px;
            overflow-y:auto;
            overflow-x:hidden;
        }

        div#books_list_template, div#books_selected_template {
            display: none;
        }

        img.book_icon {
            height: 116px;
            width: 80px;
            float: left;
            margin-right: 10px;
        }

        div.book_info {
            height: 90px;
        }

        div.book_info div {
            padding-bottom: 4px;
            padding-top: 2px;
        }

        span.title {
            color: #555555;
            display: block;
            width: 50px;
            float: left;
        }

        span.book_name {
            font-weight: bold;
            display:block;
        }

        div.select_button {
            width: 50px;
            height: 17px;
            float: left;
            background-image:url('<c:url value="/images/select_button.gif"/>');
            padding-left: 30px;
            padding-top: 4px;
        }


        div.selected_title {
            width: 160px;
            float: left;
        }

        span.selected_book {
            height: 25px;
            font-weight: bold;
            display: block;
            overflow: hidden;
        }

        span.selected_author {
            height: 25px;
            display: block;
            overflow: hidden;
        }

        div.selected_quantity, div.selected_price {
            width: 50px;
            text-align: center;
            float: right;
        }


        div.clear_button {
            width: 50px;
            height: 17px;
            float: right;
            background-image:url('<c:url value="/images/clear_button.gif"/>');
            padding-left: 30px;
            padding-top: 4px;
            cursor: pointer;
        }


        div#category {
            width:500px;
            height:30px;
            float: left;
        }

        span.category {
            padding-top: 4px;
            display: block;
            float: left;
            font-size:9pt;
            color: #555555;
            width: 70px;
        }


        div.total {
            border-top: 1px solid #A4BED4;
            width: 100%;
            padding-top: 12px;
            height: 26px;
            font-size: 10pt;
            font-weight: bold;
            font-family: 'Verdana';
            text-align: center;
            background-image:url('<c:url value="/images/sky_blue_grid.png"/>');
        }

        span#total {
            color: #2fa600;
        }


        div.order_button {
            width: 49px;
            height: 17px;
            float: right;
            background-image: url('<c:url value="/images/order_button.gif"/>');
            padding-left: 30px;
            padding-top: 4px;
            cursor: pointer;
            margin-right: 6px;
        }

    </style>

    <script>
        var books_list,books_selected;
        var toolBar;
        var category;
        var inputCatalogDataUrl = "<c:url value="store_catalog_data_view_data.jsp"/>";
        var categoriesDataUrl = "<c:url value="store_catalog_categories_data.jsp"/>";

        function doOnLoad() {

            toolBar = new dhtmlXToolbarObject("toolBarObj");
            setupToolBar(toolBar)
            books_list = new dhtmlXDataView({
                container: "books_list_cont",
                type:{
                    template: "html->books_list_template",
                    height:120,
                    width: 400
                }
            });
            books_list.on_click.select_button = select_clicked;
            books_list.load(inputCatalogDataUrl,null);

            books_selected = new dhtmlXDataView({
                container: "books_selected_data",
                type:{
                    template: "html->books_selected_template",
                    height:50,
                    width: 293
                },
                height:"auto",
                select: false
            });
            books_selected.attachEvent("onItemDblClick", dec_quantity);

            window.dhx_globalImgPath='<c:url value="/images/"/>';
            var category = new dhtmlXCombo("category", "alfa2", 200);
            category.readonly(1)
            category.attachEvent("onSelectionChange", select_category);
            category.loadXML(categoriesDataUrl);
        }

        function select_clicked(e) {
            var id = books_list.locate(e);
            var is_added = books_selected.exists(id);

            if (!is_added){
                books_list.copy(id, 0, books_selected, id);
                books_selected.get(id).quantity=1;
                books_selected.refresh();
            } else {
                books_selected.get(id).quantity++;
            }
            books_list.select(id);
            books_selected.select(id);

            books_selected.refresh(id);
            total_count();
        }

        function clear_selected() {
            books_selected.clearAll();
            total_count();
        }

        function select_category() {
            var cat = this.getSelectedValue();
            books_list.filter("#category#", cat);
        }

        function dec_quantity(id) {
            var book = books_selected.get(id);
            book.quantity--;
            if (book.quantity === 0) {
                books_selected.remove(id);
            }else {
                books_selected.refresh(id);
            }
            total_count();
        }

        function total_count() {
            var price = 0;
            var qty = 0;
            var bookPrice = 0;
            books_selected.data.each(function(book){
                qty = book.quantity;
                bookPrice  = book.Price;
                price += qty * bookPrice;
            })
            document.getElementById("total").innerHTML = price;
        }

        function order_selected() {
            var ids = [];
            books_selected.data.each(function(book){
                ids.push(book.id + "=" + book.quantity);
            })

            document.getElementById('order_list').value = ids.join(",");
            document.getElementById('books_order').submit();
        }

        function setupToolBar(toolbar) {
            toolbar.setIconsPath("<c:url value="/images/icons/" />");
            toolbar.addButton('btnSave', 0, "Save", "save.png", null);
            toolbar.setItemToolTip('btnSave', 'Save Input');
            toolbar.addSeparator("sep", 1);
            toolbar.addButton('btnCancel', 2, "Close", "button_cancel.gif", null);
            toolbar.setItemToolTip('btnCancel', 'Close');
            toolbar.attachEvent("onClick", onButtonClick);

            return true;
        }

        function onButtonClick(buttonId) {
            if (buttonId === 'btnSave') {
                order_selected();
            }else if (buttonId === 'btnCancel') {
                parent.closeEditWindow(false);
            }
        }

    </script>

</head>
<body onload="doOnLoad();">
<div id="toolBarObj"></div>
<div id="data_container">
    <div id="navigation">
        <div id="category">
            <span class="category">Category: </span>
        </div>
        <div class="clear_button" onclick="clear_selected();">Clear</div>
    </div>
    <div id="content">
        <div id="books_list">
            <div id="books_list_cont"></div>
        </div>
        <div id="books_selected">
            <div id="books_selected_cont">
                <div id="books_selected_data">
                    &nbsp;
                </div>
            </div>
            <div class="total">Total: <span id="total">0</span></div>
        </div>

    </div>
</div>
<form id="books_order" action="<c:url value='actions/placeInputOrder.jsp'/>" method="post">
    <input type="hidden" id="order_list" name="order_list" value="" />
</form>

<div id="books_list_template">
    <img src='#Image#' class='book_icon' style='' alt="">
    <div>
        <div class='book_info'>
            <div>
                <span class='title'>Product Name:</span>
                <span class='book_name'>#ProductName#</span>
            </div>
            <div>
                <span class='title'>Supplier:</span>
                <span class='author_name'>#Supplier#</span>
            </div>
            <div>
                <span class='title'>Price:</span>
                <span class='price'>#Price#</span>
            </div>
        </div>
        <div class='select_button'>Select</div>
    </div>
</div>

<div id="books_selected_template">
    <div class='selected_title'>
        <span class='selected_book'>#ProductName#</span>
        <span class='selected_author'>#Supplier#</span>
    </div>
    <div class='selected_price'>
        <span class='title'>Price:</span>
        <span class='price'>#Price#</span>
    </div>
    <div class='selected_quantity'>
        <span class='title'>Quantity:</span>
        <span class='quantity_name'>#quantity#</span>
    </div>
</div>
</body>

