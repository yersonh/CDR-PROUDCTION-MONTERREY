@if (config('demo.activo'))
    {{-- position:fixed hace que dompdf lo repita en todas las páginas --}}
    <div style="position: fixed; top: 36%; left: -8%; width: 116%; text-align: center; transform: rotate(-35deg); color: #b91c1c; opacity: 0.28; font-size: 46px; font-weight: bold; line-height: 1.25; z-index: 1000;">
        DEMOSTRACIÓN<br>SIN VALIDEZ OFICIAL
    </div>
@endif
