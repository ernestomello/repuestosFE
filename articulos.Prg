#include <hmg.ch>

procedure mantenimientoArticulo(cArticulo)
load window articulo
rellenoComboUnidad()
rellenoComboLocacion()
rellenoComboMoneda()
if len(alltrim(cArticulo)) != 0
	rellenoDatosArticulo(cArticulo,"codigo_barra")
	articulo.nuevo.value := 'N'
else
	borraArticulo()
	articulo.nuevo.value := 'N'
endIf

articulo.center
articulo.activate

procedure rellenoComboUnidad()
local oUnidades := oUnidad()

for i = 1 to oUnidades:lastrec()
	articulo.combo_1.addItem(alltrim(oUnidades:getRow(i):fieldGet(2)))
next

procedure rellenoComboLocacion()
local oLocacion := oLocacion()

for i = 1 to oLocacion:lastrec()
	articulo.combo_3.addItem(alltrim(oLocacion:getRow(i):fieldGet(2)))
next

procedure rellenoComboMoneda()
local oMonedas := oMoneda()

for i = 1 to oMonedas:lastrec()
	articulo.combo_2.addItem(alltrim(oMonedas:getRow(i):fieldGet(1)))
next

procedure rellenoDatosArticulo(cArticulo,cAtributo)

	local oArticulos := oArticulo(cArticulo,cAtributo)
	local cIdArticulo
	local oArticulosCompra
	local cUnidad
	local cMoneda
	local cLocacion

	if oArticulos == NIL
		MsgInfo("No se pudo cargar el articulo.")
		return
	endif
	if oArticulos:LastRec() = 0
		MsgInfo("No se encontro el articulo.")
		return
	endif

	cIdArticulo := AllTrim(oArticulos:getRow(1):fieldGet(15))
	oArticulosCompra := oArticuloCompra(cIdArticulo)
	cUnidad := nombreUnidad(oArticulos:getRow(1):fieldGet(11))
	cMoneda := signoMOneda(oArticulos:getRow(1):fieldGet(12))
	cLocacion := descripcionLocacion(oArticulos:getRow(1):fieldGet(14))

	borraArticulo()
	articulo.nuevo.value := 'N'
	articulo.text_1.value := oArticulos:getRow(1):fieldGet(1)
	articulo.text_13.value := oArticulos:getRow(1):fieldGet(15)
	
	articulo.text_2.value := oArticulos:getRow(1):fieldGet(2)
	articulo.marca.value := oArticulos:getRow(1):fieldGet(3)
	articulo.text_3.value := descripcionMarca(oArticulos:getRow(1):fieldGet(3))
	articulo.modelo.value := oArticulos:getRow(1):fieldGet(4)
	articulo.text_4.value := descripcionModelo(oArticulos:getRow(1):fieldGet(4))
	articulo.spinner_1.value := iif(oArticulos:getRow(1):fieldGet(6)!= 0,oArticulos:getRow(1):fieldGet(6),year(date()))
	articulo.text_5.value := oArticulos:getRow(1):fieldGet(5)
	articulo.text_9.value := nombreProveedor(oArticulos:getRow(1):fieldGet(5))

	articulo.text_6.value := oArticulos:getRow(1):fieldGet(8)
	articulo.text_7.value := oArticulos:getRow(1):fieldGet(9)
	articulo.text_8.value := oArticulos:getRow(1):fieldGet(10)
	articulo.text_10.value := oArticulos:getRow(1):fieldGet(13)
	if oArticulosCompra != NIL .and. oArticulosCompra:lastrec() > 0
		articulo.text_11.value := oArticulosCompra:getRow(1):fieldGet(2)
		articulo.text_12.value := oArticulosCompra:getRow(1):fieldGet(3)
	else
		articulo.text_11.value := ctod("00/00/0000")
		articulo.text_12.value := ""
	endif
	articulo.datepicker_1.value := oArticulos:getRow(1):fieldGet(7)

	for i = 1 to articulo.combo_1.itemCount
		if alltrim(articulo.combo_1.item(i)) = alltrim(cUnidad)
			articulo.combo_1.Value  := i
		endIf
	next
	for i = 1 to articulo.combo_3.itemCount
		if alltrim(articulo.combo_3.item(i)) = alltrim(cLocacion)
			articulo.combo_3.Value  := i
		endIf
	next
	for i = 1 to articulo.combo_2.itemCount
		if alltrim(articulo.combo_2.item(i)) = alltrim(cMoneda)
			articulo.combo_2.Value  := i
		endIf
	next
return

function cambioMoneda()
local nMoneda := monedaArticulo(articulo.text_1.value)
local cMoneda := articulo.combo_2.value 
iif (nMoneda = 2,articulo.text_7.fontcolor := {0,128,0},articulo.text_7.fontcolor := {0,0,0})
iif (nMoneda = 2,articulo.text_8.fontcolor := {0,128,0},articulo.text_8.fontcolor := {0,0,0})
iif (cMoneda = 3,articulo.text_7.fontcolor := {0,128,0},articulo.text_7.fontcolor := {0,0,0})
iif (cMoneda = 3,articulo.text_8.fontcolor := {0,128,0},articulo.text_8.fontcolor := {0,0,0})


function nuevoArticulo()
	borraArticulo()
	articulo.nuevo.value := 'S'
	articulo.text_1.SetFocus()
return

procedure borraArticulo()

articulo.text_1.value := ""
articulo.text_13.value := ""
articulo.text_2.value := ""
articulo.text_3.value := ""
articulo.text_4.value := ""
articulo.text_10.value := ""
articulo.text_9.value := ""
articulo.text_11.value := ctod("00/00/0000")
articulo.text_12.value := ""
articulo.text_5.value := 0
articulo.text_6.value := 22
articulo.text_7.value := 0
articulo.text_8.value := 0
articulo.marca.value := 0
articulo.modelo.value := 0
articulo.spinner_1.value := year(date())
articulo.combo_1.value := 0
articulo.combo_2.value := 0
articulo.combo_3.value := 0
// articulo.nuevo.value := 'S'



procedure buscarArticulo()
	local cCodigo := AllTrim(articulo.text_1.value)
	local cIdActual := AllTrim(articulo.text_13.value)
	local cIdEncontrado
	local nResp

	if articulo.nuevo.value == 'S'
		return
	endIf

	if Empty(cCodigo)
		busquedaGeneral('a')
		if len(alltrim(cArticuloGlobal)) != 0
			rellenoDatosArticulo(cArticuloGlobal,"codigo_barra")
			cArticuloGlobal := ""
			articulo.nuevo.value := 'N'
		endif
		return
	endif

	if existeCodigoBarras(cCodigo)
		cIdEncontrado := codigoArticulo(cCodigo)
		if !Empty(cIdActual) .and. cIdEncontrado == cIdActual
			// Mismo articulo: no recargar ni descartar cambios sin guardar.
			return
		endif
		if !Empty(cIdActual) .and. !Empty(cIdEncontrado)
			if !msgYesNo("Hay cambios sin guardar. Descartarlos y cargar el articulo " + cCodigo + "?")
				return
			endif
		endif
		rellenoDatosArticulo(cCodigo,"codigo_barra")
		articulo.nuevo.value := 'N'
		cArticuloGlobal := ""
	else
		if !Empty(cIdActual)
			// Modo edicion: el codigo nuevo no existe, se interpreta como renombre.
			if msgYesNo("No existe un articulo con el codigo " + cCodigo + "." + Chr(13) + ;
			            "Desea buscarlo en la lista?")
				busquedaGeneral('a')
				if len(alltrim(cArticuloGlobal)) != 0
					rellenoDatosArticulo(cArticuloGlobal,"codigo_barra")
					cArticuloGlobal := ""
					articulo.nuevo.value := 'N'
				endif
			else
				MsgInfo("El codigo no existe. Guarde para renombrar este articulo.")
			endif
			articulo.text_1.SetFocus()
		else
			// Modo consulta: codigo inexistente, dialogo de 3 botones.
			nResp := dialogoArticuloNoExiste(cCodigo)

			do case
			case nResp == 1   // Nuevo
				borraArticulo()
				articulo.nuevo.value := 'S'
				articulo.text_1.value := cCodigo
				articulo.text_2.SetFocus()
			case nResp == 2   // Buscar
				busquedaGeneral('a')
				if len(alltrim(cArticuloGlobal)) != 0
					rellenoDatosArticulo(cArticuloGlobal,"codigo_barra")
					cArticuloGlobal := ""
					articulo.nuevo.value := 'N'
				else
					articulo.text_1.SetFocus()
				endif
			otherwise          // Cancelar / cerrar
				articulo.text_1.SetFocus()
			endcase
		endif
	endif
return

function dialogoArticuloNoExiste(cCodigo)
	nRespuestaNoExiste := 0
	Load Window artNoExiste
	artNoExiste.Label_1.value := "El codigo " + cCodigo + " no esta dado de alta."
	artNoExiste.Center()
	artNoExiste.Activate()
return nRespuestaNoExiste

function artNoExisteInit()
	artNoExiste.Button_1.SetFocus()
return

function artNoExisteNuevo()
	nRespuestaNoExiste := 1
	Release Window artNoExiste
return

function artNoExisteBuscar()
	nRespuestaNoExiste := 2
	Release Window artNoExiste
return

function artNoExisteCancelar()
	nRespuestaNoExiste := 3
	Release Window artNoExiste
return

procedure buscaMarca()

busquedaGeneral('m')
if nsocioGlobal != 0
	articulo.text_3.value := alltrim(descripcionMarca(nSocioGlobal))
	articulo.marca.value := nSocioGlobal
	nSocioGlobal := 0
endIf

procedure buscaModelo()

busquedaGeneral('o',articulo.marca.value)
if nSocioGlobal != 0
		articulo.text_4.value := alltrim(descripcionModelo(nSocioGlobal))
		articulo.modelo.value := nSocioGlobal
		nSocioGlobal := 0
endIf

procedure buscarProveedor()
local nProveedor := articulo.text_5.value

if existeProveedor(nProveedor)
	articulo.text_9.value := nombreProveedor(nProveedor)
	articulo.text_5.value := nProveedor
else

	busquedaGeneral('p')
	if nSocioGlobal != 0
			articulo.text_9.value := nombreProveedor(nSocioGlobal)
			articulo.text_5.value := nSocioGlobal
			nSocioGlobal := 0
	endIf
endif


procedure guardarArticulo()
local nUnidad := idUnidad(articulo.combo_1.displayValue)
local nMoneda := idMoneda(articulo.combo_2.displayValue)
local nlocacion := idLocacion(articulo.combo_3.displayValue)
local cCodBarra := AllTrim(articulo.text_1.value)
local cDescripcion := substr(articulo.text_2.value,1,50)
local cIdArticulo := AllTrim(articulo.text_13.value)
local aConflicto
local cIdNuevo
local nIntento
local lOk

if !controloArticulo()
	return .f.
endif

if articulo.nuevo.value == 'S'
	// ----- ALTA -----
	aConflicto := articuloConCodigoBarra(cCodBarra, "")
	if aConflicto != NIL
		muestroConflictoCodigoBarra(aConflicto)
		return .f.
	endif

	if !iniTran()
		MsgInfo("No se pudo iniciar la transaccion.")
		return .f.
	endif

	cIdNuevo := ""
	for nIntento := 1 to 5
		cIdNuevo := proximoIdArticulo()
		if Empty(cIdNuevo)
			noTran()
			return .f.
		endif
		if !existeArticulo(cIdNuevo)
			exit
		endif
		cIdNuevo := ""
	next
	if Empty(cIdNuevo)
		noTran()
		MsgInfo("No se pudo generar un id unico. Reintente.")
		return .f.
	endif

	lOk := ingresoArticulo(cIdNuevo,cCodBarra,cDescripcion, ;
		articulo.marca.value, articulo.modelo.value, articulo.spinner_1.value, ;
		articulo.text_5.value, articulo.datepicker_1.value, ;
		articulo.text_6.value, articulo.text_7.value, articulo.text_8.value, ;
		nUnidad, nMoneda, articulo.text_10.value, nlocacion)

	if lOk
		lOk := altaArticuloCompra(cIdNuevo, articulo.text_11.value, articulo.text_12.value)
	endif

	if lOk
		if finTran()
			MsgInfo("Articulo Dado de Alta: " + cIdNuevo)
			borraArticulo()
			articulo.nuevo.value := 'N'
		else
			MsgInfo("No se pudo confirmar la transaccion. CONSULTE")
		endif
	else
		noTran()
		MsgInfo("No se pudieron guardar los datos. CONSULTE")
	endif

else
	// ----- EDICION -----
	if Empty(cIdArticulo)
		MsgInfo("Seleccione un articulo existente o presione Nuevo.")
		return .f.
	endif

	aConflicto := articuloConCodigoBarra(cCodBarra, cIdArticulo)
	if aConflicto != NIL
		muestroConflictoCodigoBarra(aConflicto)
		return .f.
	endif

	if !iniTran()
		MsgInfo("No se pudo iniciar la transaccion.")
		return .f.
	endif

	lOk := modificoArticulo(cIdArticulo,cCodBarra,cDescripcion, ;
		articulo.marca.value, articulo.modelo.value, articulo.spinner_1.value, ;
		articulo.text_5.value, articulo.datepicker_1.value, ;
		articulo.text_6.value, articulo.text_7.value, articulo.text_8.value, ;
		nUnidad, nMoneda, articulo.text_10.value, nlocacion)

	if lOk
		if existeArticuloCompra(cIdArticulo)
			lOk := modificoArticuloCompra(cIdArticulo, articulo.text_11.value, articulo.text_12.value)
		else
			lOk := altaArticuloCompra(cIdArticulo, articulo.text_11.value, articulo.text_12.value)
		endif
	endif

	if lOk
		if finTran()
			MsgInfo("Articulo Modificado")
			borraArticulo()
			articulo.nuevo.value := 'N'
		else
			MsgInfo("No se pudo confirmar la transaccion. CONSULTE")
		endif
	else
		noTran()
		MsgInfo("No se pudieron guardar los datos. CONSULTE")
	endif
endif
return

function controloArticulo()

if Empty(AllTrim(articulo.text_1.value))
	msginfo("El Codigo de Barras NO Puede estar Vacio")
	articulo.text_1.setfocus
	return .f.
endif

if Empty(AllTrim(articulo.text_2.value))
	msginfo("La Descripcion NO Puede estar Vacia")
	articulo.text_2.setfocus
	return .f.
endif

if len(articulo.text_3.value) = 0
	msginfo("Debe indicar una Marca")
	articulo.text_3.setfocus
	return .f.
endif

if articulo.text_5.value = 0
	msginfo("Debe Indicar un Proveedor")
	articulo.text_5.setfocus
	return .f.
endif

if articulo.combo_2.value = 0
	msginfo("Debe Indicar una Moneda")
	articulo.combo_2.setfocus
	return .f.
endif
if articulo.text_7.value = 0
	msginfo("Debe Indicar un Precio de costo")
	articulo.text_7.setfocus
	return .f.
endif

if articulo.text_8.value = 0
	msginfo("Debe Indicar un Precio de Venta")
	articulo.text_8.setfocus
	return .f.
endif

if len(alltrim(dtos(articulo.text_11.value))) = 0
	msginfo("Debe Indicar una Fecha de Compra")
	articulo.text_11.setfocus
	return .f.
endif


return .t.
*************************************************
*************************************************
******Implementaciones del modelo ***************
*************************************************
*************************************************
function ingresoArticulo(cIdArticulo,cCodBarra,cDescripcion,nMarca,nModelo,nAnio,nProveedor,dFecha,niva,nCosto,nVenta,nUnidad,nMoneda,cDatosInternos,nLocacion)
local cQuery, oQuery

cQuery := " insert into articulo values( '"+escapaSql(cCodBarra)+"' , '"+escapaSql(cDescripcion)+"',  "
cQuery += " "+str(nMarca)+", "
cQuery += " "+str(nModelo)+", "
cQuery += " "+str(nProveedor)+", "
cQuery += " "+str(nAnio)+", "
cQuery += " '"+dtos(dFecha)+"', "
cQuery += " "+str(niva)+", "
cQuery += " "+str(nCosto)+", "
cQuery += " "+str(nVenta)+", "
cQuery += " "+str(nUnidad)+", "
cQuery += " "+str(nMoneda)+", "
cQuery += " '"+escapaSql(cDatosInternos)+"',"
cQuery += " "+str(nLocacion)+" ,'"+escapaSql(cIdArticulo)+"')"

oQuery := oServer:Query(cQuery)
If oQuery:NetErr()
	if at('PRIMARY',oQuery:Error()) != 0
		MsgInfo("El id generado ya existe. Reintente.")
	elseif at('codigo_barra_UNIQUE',oQuery:Error()) != 0 .or. at('Duplicate entry',oQuery:Error()) != 0
		MsgInfo("El codigo de barras ya existe.")
	else
		MsgInfo("SQL INSERT error "+cQuery+": " + oQuery:Error())
	endIf
	return .f.
else
	return .t.
endIf

function modificoArticulo(cIdArticulo,cCodBarra,cDescripcion,nMarca,nModelo,nAnio,nProveedor,dFecha,niva,nCosto,nVenta,nUnidad,nMoneda,cDatosInternos,nLocacion)
local cQuery, oQuery

cQuery := " update articulo set "
cQuery += " descripcion = '"+escapaSql(cDescripcion)+"',  "
cQuery += " id_marca = "+str(nMarca)+", "
cQuery += " id_modelo = "+str(nModelo)+", "
cQuery += " anio = "+str(nAnio)+", "
cQuery += " id_proveedor = "+str(nProveedor)+", "
cQuery += " fecha_precio ='"+dtos(dFecha)+"', "
cQuery += " iva = "+str(niva)+", "
cQuery += " precio_costo = "+str(nCosto)+", "
cQuery += " precio_venta = "+str(nVenta)+", "
cQuery += " unidad = "+str(nUnidad)+", "
cQuery += " moneda = "+str(nMoneda)+", "
cQuery += " dato_interno = '"+escapaSql(cDatosInternos)+"', "
cQuery += " id_locacion = "+str(nLocacion)+", "
cQuery += " codigo_barra = '"+escapaSql(cCodBarra)+"' "
cQuery += " where id_articulo = '"+escapaSql(cIdArticulo)+"' "

oQuery := oServer:Query(cQuery)
If oQuery:NetErr()
	if at('codigo_barra_UNIQUE',oQuery:Error()) != 0 .or. at('Duplicate entry',oQuery:Error()) != 0
		MsgInfo("El codigo de barras ya pertenece a otro articulo.")
	else
		MsgInfo("SQL UPDATE error "+cQuery+": " + oQuery:Error())
	endIf
	return .f.
else
	return .t.
endIf

function oArticulo(nArticulo, cAtributo)
local cQuery
local oQuery

cQuery := "select * from articulo where "+cAtributo+" = '"+escapaSql(AllTrim(nArticulo))+"' "

oQuery := oServer:Query(cQuery)
If oQuery:NetErr()												
  MsgInfo("SQL SELECT error "+cQuery+": " + oQuery:Error())
else
  return oQuery
endIf


function codigoBarraArticulo(nArticulo)
local cQuery
local oQuery

cQuery := "select codigo_barra from articulo where codigo_barra = '" + ;
          escapaSql(AllTrim(nArticulo)) + "' "

oQuery := oServer:Query(cQuery)
If oQuery:NetErr()
  MsgInfo("SQL SELECT error "+cQuery+": " + oQuery:Error())
  return ""
else
  if oQuery:LastRec() = 0
     return ""
  endif
  return AllTrim(oQuery:GetRow(1):FieldGet(1))
endIf

function codigoArticulo(nArticulo)
	local cQuery
	local oQuery

	cQuery := "select id_articulo from articulo where codigo_barra = '" + ;
	          escapaSql(AllTrim(nArticulo)) + "'"

	oQuery := oServer:Query(cQuery)
	If oQuery:NetErr()
		MsgInfo("SQL SELECT error "+cQuery+": " + oQuery:Error())
		return ""
	else
		if oQuery:LastRec() = 0
			return ""
		endif
		return AllTrim(oQuery:GetRow(1):FieldGet(1))
	endIf

function descripcionArticulo(nArticulo)
local cQuery
local oQuery

cQuery := "select descripcion from articulo where  codigo_barra = '"+escapaSql(AllTrim(nArticulo))+"'"

oQuery := oServer:Query(cQuery)
If oQuery:NetErr()												
  MsgInfo("SQL SELECT error "+cQuery+": " + oQuery:Error())
else
  return alltrim(oQuery:GetRow(1):fieldGet(1))
endIf

function locacionArticulo(nArticulo)
local cQuery
local oQuery

cQuery := " select l.descripcion "
cQuery += " from articulo a, locacion l "
cQuery += " where  a.id_locacion = l.id_locacion and a.codigo_barra = '"+escapaSql(AllTrim(nArticulo))+"'"

oQuery := oServer:Query(cQuery)
If oQuery:NetErr()												
  MsgInfo("SQL SELECT error: " + oQuery:Error())
else
  return alltrim(oQuery:GetRow(1):fieldGet(1))
endIf


function precioVenta(nArticulo)
local cQuery
local oQuery

cQuery := "select precio_venta from articulo where  codigo_barra = '"+escapaSql(AllTrim(nArticulo))+"'"

oQuery := oServer:Query(cQuery)
If oQuery:NetErr()												
  MsgInfo("SQL SELECT error: " + oQuery:Error())
else
  return oQuery:GetRow(1):fieldGet(1)
endIf

function precioCosto(nArticulo)
local cQuery
local oQuery

cQuery := "select precio_costo from articulo where  codigo_barra = '"+escapaSql(AllTrim(nArticulo))+"'"

oQuery := oServer:Query(cQuery)
If oQuery:NetErr()												
  MsgInfo("SQL SELECT error: " + oQuery:Error())
else
  return oQuery:GetRow(1):fieldGet(1)
endIf

function fechaPrecio(nArticulo)
local cQuery
local oQuery

cQuery := "select fecha_precio from articulo where  codigo_barra = '"+escapaSql(AllTrim(nArticulo))+"'"

oQuery := oServer:Query(cQuery)
If oQuery:NetErr()												
  MsgInfo("SQL SELECT error: " + oQuery:Error())
else
  return oQuery:GetRow(1):fieldGet(1)
endIf

function id_marca(nArticulo)
local cQuery
local oQuery

cQuery := "select id_marca from articulo where  codigo_barra = '"+escapaSql(AllTrim(nArticulo))+"'"

oQuery := oServer:Query(cQuery)
If oQuery:NetErr()												
  MsgInfo("SQL SELECT error: " + oQuery:Error())
else
  return oQuery:GetRow(1):fieldGet(1)
endIf

function monedaArticulo(nArticulo)
local cQuery
local oQuery

cQuery := "select moneda from articulo where  codigo_barra = '"+escapaSql(AllTrim(nArticulo))+"'"

oQuery := oServer:Query(cQuery)
If oQuery:NetErr()												
  MsgInfo("SQL SELECT error: " + oQuery:Error())
else
  return oQuery:GetRow(1):fieldGet(1)
endIf

function id_modelo(nArticulo)
local cQuery
local oQuery

cQuery := "select id_modelo from articulo where  codigo_barra = '"+escapaSql(AllTrim(nArticulo))+"'"

oQuery := oServer:Query(cQuery)
If oQuery:NetErr()												
  MsgInfo("SQL SELECT error: " + oQuery:Error())
else
  return oQuery:GetRow(1):fieldGet(1)
endIf

function anio(nArticulo)
local cQuery
local oQuery

cQuery := "select anio from articulo where  codigo_barra = '"+escapaSql(AllTrim(nArticulo))+"'"

oQuery := oServer:Query(cQuery)
If oQuery:NetErr()												
  MsgInfo("SQL SELECT error: " + oQuery:Error())
else
  return oQuery:GetRow(1):fieldGet(1)
endIf
function id_proveedor(nArticulo)
local cQuery
local oQuery

cQuery := "select id_proveedor from articulo where  codigo_barra = '"+escapaSql(AllTrim(nArticulo))+"'"

oQuery := oServer:Query(cQuery)
If oQuery:NetErr()												
  MsgInfo("SQL SELECT error: " + oQuery:Error())
else
  return oQuery:GetRow(1):fieldGet(1)
endIf

function iva(nArticulo)
local cQuery
local oQuery

cQuery := "select iva from articulo where  codigo_barra = '"+escapaSql(AllTrim(nArticulo))+"'"

oQuery := oServer:Query(cQuery)
If oQuery:NetErr()												
  MsgInfo("SQL SELECT error: " + oQuery:Error())
else
  return oQuery:GetRow(1):fieldGet(1)
endIf

function unidad(nArticulo)
local cQuery
local oQuery

cQuery := "select unidad from articulo where  codigo_barra = '"+escapaSql(AllTrim(nArticulo))+"'"

oQuery := oServer:Query(cQuery)
If oQuery:NetErr()												
  MsgInfo("SQL SELECT error: " + oQuery:Error())
else
  return oQuery:GetRow(1):fieldGet(1)
endIf

function existeCodigoBarras(nArticulo)
	local cQuery
	local oQuery

	cQuery := "select * from articulo where codigo_barra = '" + ;
	          escapaSql(AllTrim(nArticulo)) + "' "

	oQuery := oServer:Query(cQuery)
	If oQuery:NetErr()
		MsgInfo("SQL SELECT error: " + oQuery:Error())
		return .f.
	endIf

	if oQuery:LastRec() > 0
		return .t.
	endif
return .f.

function existeArticulo(nArticulo)
	local cQuery
	local oQuery

	cQuery := "select * from articulo where id_articulo = '" + ;
	          escapaSql(AllTrim(nArticulo)) + "' "

	oQuery := oServer:Query(cQuery)
	If oQuery:NetErr()
		MsgInfo("SQL SELECT error: " + oQuery:Error())
		return .f.
	endIf

	if oQuery:LastRec() > 0
		return .t.
	endIf
return .f.

function modificoPrecioVenta(nArticulo,nImporte)  
local cQuery
local oQuery

cQuery := "update articulo set precio_venta= "+str(nImporte)+", fecha_precio = current_date where  codigo_barra = '"+escapaSql(AllTrim(nArticulo))+"' "

oQuery := oServer:Query(cQuery)
If oQuery:NetErr()												
  MsgInfo("SQL SELECT error: " + oQuery:Error())
endIf

if oQuery:LastRec() > 0
    return .t.
  else
    return .f.
  endif

function escapaSql(cCadena)
	cCadena := StrTran(cCadena, "'", "''")
	cCadena := StrTran(cCadena, Chr(92), Chr(92) + Chr(92))
return cCadena

function proximoIdArticulo()
	local oQuery, cQuery, nValor

	oQuery := oServer:Query("select valor from secuencia where nombre = 'articulo'")
	if oQuery:NetErr() .or. oQuery:LastRec() = 0
		MsgInfo("Falta la fila 'articulo' en la tabla secuencia. Ejecute la migracion.")
		return ""
	endif

	cQuery := "update secuencia set valor = last_insert_id(valor + 1) " + ;
	          "where nombre = 'articulo'"
	oQuery := oServer:Query(cQuery)
	if oQuery:NetErr()
		MsgInfo("No se pudo generar el id de articulo: " + oQuery:Error())
		return ""
	endif

	oQuery := oServer:Query("select last_insert_id()")
	if oQuery:NetErr() .or. oQuery:LastRec() = 0
		MsgInfo("No se pudo leer el id de articulo generado")
		return ""
	endif

	nValor := Val(AllTrim(hb_ValToStr(oQuery:GetRow(1):FieldGet(1))))
return "A" + PadL(AllTrim(Str(nValor)), 9, "0")

function articuloConCodigoBarra(cCodBarra, cIdExcluir)
	local cQuery, oQuery

	cQuery := "select id_articulo, descripcion from articulo " + ;
	          "where codigo_barra = '" + escapaSql(cCodBarra) + "'"
	if !Empty(cIdExcluir)
		cQuery += " and id_articulo <> '" + escapaSql(cIdExcluir) + "'"
	endif
	cQuery += " limit 1"

	oQuery := oServer:Query(cQuery)
	if oQuery:NetErr()
		MsgInfo("SQL SELECT error: " + oQuery:Error())
		return { "!ERROR", "No se pudo validar el codigo de barras" }
	endif
	if oQuery:LastRec() = 0
		return NIL
	endif

return { AllTrim(oQuery:GetRow(1):FieldGet(1)), ;
         AllTrim(oQuery:GetRow(1):FieldGet(2)) }

procedure muestroConflictoCodigoBarra(aConflicto)
	if aConflicto[1] == "!ERROR"
		MsgInfo(aConflicto[2])
	else
		MsgInfo("El codigo de barras " + AllTrim(articulo.text_1.value) + ;
		        " ya pertenece al articulo " + aConflicto[1] + " - " + aConflicto[2])
	endif
	articulo.text_1.SetFocus()
return

