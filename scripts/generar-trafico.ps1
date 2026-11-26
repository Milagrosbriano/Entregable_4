param([int]$Cantidad = 30)
$ErrorActionPreference = "Stop"

$pf = Start-Process kubectl -ArgumentList "port-forward -n gestor-gastos svc/gestor-gastos-frontend 18080:8080" -WindowStyle Hidden -PassThru
Start-Sleep 3

try {
    $categorias = "Comida", "Transporte", "Ocio", "Servicios", "Otros"
    for ($i = 1; $i -le $Cantidad; $i++) {
        $gasto = @{ descripcion = "Gasto de prueba $i"; monto = Get-Random -Minimum 100 -Maximum 2000; categoria = $categorias | Get-Random } | ConvertTo-Json
        Invoke-RestMethod -Method Post -Uri http://localhost:18080/api/gastos -ContentType "application/json" -Body $gasto | Out-Null
        Invoke-RestMethod http://localhost:18080/api/gastos | Out-Null
        Start-Sleep -Milliseconds 500
    }
    "Listo: $Cantidad gastos creados"
}
finally {
    Stop-Process -Id $pf.Id
}
