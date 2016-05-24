var ones = new Array(
    '',
    ' one',
    ' two',
    ' three',
    ' four',
    ' five',
    ' six',
    ' seven',
    ' eight',
    ' nine',
    ' ten',
    ' eleven',
    ' twelve',
    ' thirteen',
    ' fourteen',
    ' fifteen',
    ' sixteen',
    ' seventeen',
    ' eighteen',
    ' nineteen'
);

var tens = new Array(
    '',
    '',
    ' twenty',
    ' thirty',
    ' forty',
    ' fifty',
    ' sixty',
    ' seventy',
    ' eighty',
    ' ninety'
);

var triplets = new Array(
    '',
    ' thousand',
    ' million',
    ' billion',
    ' trillion',
    ' quadrillion',
    ' quintillion',
    ' sextillion',
    ' septillion',
    ' octillion',
    ' nonillion'
);

function convertTri(num, tri) {
    var str = '', comma = '',
        r = Math.round(( num / 1000 ) - 0.5),
        x = Math.round(( num / 100 ) - 0.5) % 10,
        y = Math.round(( num % 100 ) - 0.5);
    if (x > 0) { // hundreds
        str = ones[x] + ' hundred';
    }
    if (y < 20) { // ones and tens
        str += ones[y];
    } else {
        str += tens[Math.round((y / 10) - 0.5)] + ones[y % 10];
    }
    if (str) { // thousands
        str += triplets[tri];
    }
    if (r > 0) { // continue recursing?
        if (str) {
            comma += ',';
        }
        return convertTri(r, tri + 1) + comma + str;
    }
    return str;
}

function update(wordsField, numberField) {
    var num = document.getElementById(numberField).value, number, flip = 1, txt, t, decimalPart, deciWord = 'zero', isDecimal = 'false';
    if (!num) {
        return;
    }


    //now we need to remove the decimal point if any exist
    if (num.indexOf('.') > 0) {
        /*var index = num.indexOf('.');
         num = num.substring(0,index);*/
//        num = roundNumber(num,2);

        var splitResult = num.split('.');
        num = splitResult[0];
        decimalPart = (!isEmpty(splitResult[1]) ? splitResult[1] : "0" );
        isDecimal = 'true';

    }
    while (( num.charAt() == ' ' || num.charAt() == '0' ) && num.length > 1) {
        num = num.substring(1);
        if (num.charAt() == '-') {
            flip *= -1;
            num = num.substring(1);
        }
    }
    num = num.replace(/[^0-9]/g, '');
    number = parseInt(num, 10);
    if (isDecimal == 'true') {
        var decimalNumber = parseInt(decimalPart, 10);
        if (decimalNumber != 0) {
            deciWord = convertTri(decimalNumber, 0);
        } else {
            deciWord = "zero";
        }

    }
    t = number ? ( ( flip < 0 ? 'minus' : '' ) + convertTri(number, 0) + (' kwacha ') + deciWord + ' ngwee only' ) : 'zero';
    txt = t;
    document.getElementById(wordsField).value = txt;
}

function ran(n, numberField) {
    document.getElementById(numberField).value =
        ( n || new String(Math.random()).substring(Math.ceil(Math.random() * 16) + 1) ).replace(/[^-\d]/g, '');
    update();
}

/*function roundNumber(num,dec){
 var result = Math.round(num*Math.pow(10,dec))/Math.pow(10,dec);
 return result;
 }*/
//ran( window.location.hash || '' );