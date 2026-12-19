<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.views.Beneficiary" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.Date" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

<%
    SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yy HH:mm:ss");
    String beneficiaryId = request.getParameter("beneficiaryId");
    Beneficiary beneficiary = ConsoleApplicationCore.getInstance().getBeneficiaryResource().getFarmerById(Long.valueOf(beneficiaryId)).getPayload();
    pageContext.setAttribute("beneficiary",beneficiary);
    Date today = new Date();
    pageContext.setAttribute("today", today);

%>

<head>
    <title>No Context</title>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <link rel="stylesheet" type="text/css" href="<c:url value="/css/window-date-picker.css"/>"  >
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlx.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/layout/codebase/skins/dhtmlxlayout_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/windows/codebase/skins/dhtmlxwindows_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlxDataView/codebase/dhtmlxdataview.css"/>">



    <script type="text/javascript" src="http://ajax.googleapis.com/ajax/libs/jquery/1.9.1/jquery.js"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcommon.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcontainer.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlxDataView/codebase/dhtmlxdataview.js"/>"></script>

    <script type="text/javascript" src="<c:url value="/javascript/window-date-picker.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>

    <style>

        body {
            color: #000000;
            font-family:Tahoma;
            font-size:8pt;
        }

        div#data_container {
            border: 1px solid #A4BED4;
            background-color:white;
            width:750px;
            height:500px;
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
            height: 470px;
            width: 780px;
        }

        div#productCatalogDataView {
            width: 436px;
            height: 470px;
            float: left;
        }

        div#books_list_cont {
            height: 98%;
            width: 100%;
        }

        div#cartProductsDataView {
            width: 313px;
            height: 470px;
            float: left;
            border-left: 1px solid #A4BED4;
        }

        div#books_selected_cont {
            width: 100%;
            height: 420px;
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
            width: 75px;
            float: left;
        }

        span.book_name {
            font-weight: bold;
            display:block;
        }

        span.product_type {
            font-weight: bold;
            display:block;
        }

        span.product_supplier {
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


        div.date_button {
            width: 20px;
            height: 20px;
            float: left;
            background-image:url('<c:url value="/images/icons/calendar.png"/>');
            cursor: pointer;
        }


        div#category {
            width:300px;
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

        div#date {
            width:250px;
            height:30px;
            float: left;
        }

        input.dateInput {
            padding-top: 4px;
            display: block;
            float: left;
            font-size:9pt;
            color: #555555;
            width: 200px;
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

        
    </style>

    <script>
        var productCatalogDataView,cartProductsDataView;
        var toolBar;
        var category;
        var inputCatalogDataUrl = "<c:url value="store_catalog_data_view_data.jsp"/>";
        var categoriesDataUrl = "<c:url value="store_catalog_categories_data.jsp"/>";
        var picker;
        function doOnLoad() {

            toolBar = new dhtmlXToolbarObject("toolBarObj");
            setupToolBar(toolBar)
            productCatalogDataView = new dhtmlXDataView({
                container: "books_list_cont",
                type:{
                    template: "html->books_list_template",
                    height:120,
                    width: 400
                }
            });
            productCatalogDataView.on_click.select_button = addSelected;
            productCatalogDataView.load(inputCatalogDataUrl,null);

            cartProductsDataView = new dhtmlXDataView({
                container: "books_selected_data",
                type:{
                    template: "html->books_selected_template",
                    height:100,
                    width: 293
                },
                height:"auto",
                select: false
            });
            cartProductsDataView.attachEvent("onItemDblClick", decreaseQuantity);

            window.dhx_globalImgPath='<c:url value="/images/"/>';
            try {
                var category = new dhtmlXCombo("category", "alfa2", 200);
                category.readonly(1);
                category.attachEvent("onSelectionChange", filterCategory);
                category.loadXML(categoriesDataUrl);
            }catch(err){
                alert(err.message);
            }
        }

        function addSelected(e) {
            var id = productCatalogDataView.locate(e);
            var temp = id.split("@");
            var cartInputId = temp[0];
            var catalogId = temp[1];
            var is_added = cartProductsDataView.exists(cartInputId);
            if (!is_added){
                productCatalogDataView.copy(id, 0, cartProductsDataView, cartInputId);
                cartProductsDataView.get(cartInputId).quantity=1;
                cartProductsDataView.refresh();
            } else {
                try {
                    var cartProduct = cartProductsDataView.get(cartInputId);
                    var catalogProduct = productCatalogDataView.get(id);
                    var inputIsFromSupplier = checkProductionSupplier(catalogProduct.supplier, cartProduct.supplier);
                    if (inputIsFromSupplier) {
                        cartProductsDataView.get(cartInputId).quantity++;
                    }else{
                        alert("This product is already added to the cart, from "+cartProduct.supplier+".");
                    }
                }catch(err){
                    alert(err.message);
                }
            }
            productCatalogDataView.select(id);
            cartProductsDataView.select(cartInputId);
            cartProductsDataView.refresh(cartInputId);
            totalCurrentOrder();
        }

        function checkProductionSupplier(catalogSupplier,cartSupplier){
            if (catalogSupplier.trim().toUpperCase()===cartSupplier.trim().toUpperCase()) {
                return true;
            }else {
                return false;
            }
        }

        function clearShoppingCart() {
            cartProductsDataView.clearAll();
            totalCurrentOrder();
        }

        function filterCategory() {
            var cat = this.getSelectedValue();
            productCatalogDataView.filter("#category#", cat);
        }

        function decreaseQuantity(id) {
            var book = cartProductsDataView.get(id);
            book.quantity--;
            if (book.quantity === 0) {
                cartProductsDataView.remove(id);
            }else {
                cartProductsDataView.refresh(id);
            }
            totalCurrentOrder();
        }

        function totalCurrentOrder() {
            var price = 0;
            var qty = 0;
            var productPrice = 0;
            cartProductsDataView.data.each(function(book){
                qty = book.quantity;
                productPrice  = book.price;
                price += qty * productPrice;
            })
            document.getElementById("total").innerHTML = price.toFixed(2);
        }

        function submitInputOrder() {
            var ids = [];
            cartProductsDataView.data.each(function(book){
                ids.push(book.catalogId + "~" + book.quantity);
            })
            var products = ids.join(",");
            var orderDateInput = document.getElementById("orderDateInput");
            var total = document.getElementById("total").innerHTML;
            $.ajax({
                url: "<c:url value='actions/placeInputOrder.jsp'/>",
                method: "POST",
                data: {schemeId:${param.schemeId}, total:total,orderDateInput:orderDateInput.value ,order_list:products,farmerId:${beneficiary.beneficiaryId},destinationLocationId:${beneficiary.registrationLocationId}},
                success: function () {
                    closeWindow();
                },
                error: function () {
                    console.log('Processing error');
                }
            });
        }

        function setupToolBar(toolbar) {
            toolbar.setIconsPath("<c:url value="/images/icons/" />");
            toolbar.addButton('btnSave', 0, "Save", "save.png", null);
            toolbar.setItemToolTip('btnSave', 'Save Purchase');
            toolbar.addSeparator("sep", 1);
            toolbar.addButton('btnClear', 2, "Clear", "delete.gif", null);
            toolbar.setItemToolTip('btnClear', 'Clear Cart');
            toolbar.addSeparator("sep", 3);
            toolbar.addButton('btnCancel', 4, "Close", "button_close.gif", null);
            toolbar.setItemToolTip('btnCancel', 'Close');
            toolbar.attachEvent("onClick", onButtonClick);

            return true;
        }

        function onButtonClick(buttonId) {
            if (buttonId === 'btnSave') {
                submitInputOrder();
            }else if (buttonId === 'btnClear') {
                clearShoppingCart();
            }else if (buttonId === 'btnCancel') {
                closeWindow()
            }
        }

        function closeWindow(){
            parent.closeProductOrderWindow(false);
        }

        function displayCalendar(format){
            try {
                if(!picker) {
                    picker = new WindowDatePicker({
                        el: '#picker',
                        toggleEl: '#dateButton',
                        inputEl: '#orderDateInput',
                        dateType: "DD/MM/YYYY",
                    });
                    picker.open();
                }
            }catch(err){
                alert(err.message);
            }
        }

    </script>
</head>
<c:set var="dateFormat" value="dd/MM/yyyy"/>
<body onload="doOnLoad();">
<form id="books_order" action="<c:url value='actions/placeInputOrder.jsp'/>" method="post">
<div id="toolBarObj"></div>
<div id="data_container">
    <div id="navigation">
        <div id="category">
            <span class="category">Category: </span>
        </div>
        <div id="date">
            <input class="dateInput" name="orderDateInput" id="orderDateInput" value="<fmt:formatDate pattern='${dateFormat}' value='${today}'/>"/>
        </div>
        <div id="picker"></div>
        <div class="date_button" id="dateButton" onclick="displayCalendar('${dateFormat}');"></div>
    </div>
    <div id="content">
        <div id="productCatalogDataView">
            <div id="books_list_cont"></div>
        </div>
        <div id="cartProductsDataView">
            <div id="books_selected_cont">
                <div id="books_selected_data">
                    &nbsp;
                </div>
            </div>
            <div class="total">Total: <span id="total">0</span></div>
        </div>
    </div>
</div>
    <input type="hidden" id="order_list" name="order_list" value="" />
    <input type="hidden" id="farmerId" name="farmerId" value="${beneficiary.beneficiaryId}" />
    <input type="hidden" id="destinationLocationId" name="destinationLocationId" value="${beneficiary.registrationLocationId}" />
</form>

<div id="books_list_template">
    <img src='#image#' class='book_icon' style='' alt="">
    <div>
        <div class='book_info'>
            <div>
                <span class='title'>Name:</span>
                <span class='book_name'>#productName#</span>
            </div>
            <div>
                <span class='title'>Type:</span>
                <span class='product_type'>#category#</span>
            </div>
            <div>
                <span class='title'>Supplier:</span>
                <span class='product_supplier'>#supplier#</span>
            </div>
            <div>
                <span class='title'>Price:</span>
                <span class='product_price'>#price#</span>
            </div>
            <div class='catalog_id'>
                <span class='title'>Product:</span>
                <span class='quantity_name'>#catalogId#</span>
            </div>
        </div>
        <div class='select_button'>Select</div>
    </div>
</div>

<div id="books_selected_template">
    <div class='selected_title'>
        <span class='selected_book'>#productName#</span>
        <span class='selected_author'>#supplier#</span>
    </div>
    <div class='selected_price'>
        <span class='title'>Price:</span>
        <span class='price'>#price#</span>
    </div>
    <div class='selected_quantity'>
        <span class='title'>Quantity:</span>
        <span class='quantity_name'>#quantity#</span>
    </div>
    <div class='catalog_id'>
        <span class='title'>Product:</span>
        <span class='quantity_name'>#catalogId#</span>
    </div>
</div>
</body>

