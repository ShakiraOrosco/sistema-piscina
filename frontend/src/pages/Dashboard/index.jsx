import { useEffect, useRef, useState } from 'react'
import { monitoringApi } from '../../services/api'
import { useAuth } from '../../context/AuthContext'
import PrediccionPanel from '../../components/PrediccionPanel'
import DosificacionMonitor from '../../components/DosificacionMonitor'
import { calcularLitrosSolucion } from '../../components/DosificacionModal'
import ReportesModal from '../../components/ReportesModal'
import {
  ResponsiveContainer,
  ComposedChart,
  Area,
  Line,
  XAxis,
  YAxis,
  CartesianGrid,
  Tooltip,
  Legend,
  ReferenceLine
} from 'recharts'

export default function Dashboard() {
  const { session, showError } = useAuth()
  const [sensorData, setSensorData] = useState(null)
  const [loadingSensors, setLoadingSensors] = useState(false)
  const [jornadaDisponible, setJornadaDisponible] = useState(true)
  const [selectedSensor, setSelectedSensor] = useState('ph') // 'ph' | 'turbidez' | 'temperatura' | 'todos'
  const [showReportModal, setShowReportModal] = useState(false)
  const isFetchingRef = useRef(false)

  // Consulta periódica del estado general de la jornada y las alertas activas
  const loadSensorData = async (force = false) => {
    if (isFetchingRef.current && !force) return
    isFetchingRef.current = true
    setLoadingSensors(true)
    try {
      const [{ data: state }, { data: alerts }] = await Promise.all([
        monitoringApi.get('/api/estado_actual'),
        monitoringApi.get('/api/alertas'),
      ])
      setSensorData({ ...state, alertas: alerts })
      setJornadaDisponible(true)
    } catch (requestError) {
      setSensorData(null)
      if (requestError.response?.status === 404) {
        setJornadaDisponible(false)
      } else if (showError) {
        showError(requestError.response?.data?.detail || 'No se pudieron cargar las lecturas de los sensores')
      }
    } finally {
      setLoadingSensors(false)
      isFetchingRef.current = false
    }
  }

  // Polling automático cada 12 segundos mientras la pestaña del navegador esté activa
  useEffect(() => {
    loadSensorData(true)
    const intervalId = window.setInterval(() => {
      if (!document.hidden) {
        loadSensorData(false)
      }
    }, 12000)
    return () => window.clearInterval(intervalId)
  }, [])

  // Dispara manualmente el recálculo de la predicción LSTM con los datos actuales
  const predecirAhora = async () => {
    try {
      await monitoringApi.post('/api/predecir')
      await loadSensorData()
    } catch (requestError) {
      if (showError) {
        showError(requestError.response?.data?.detail || 'No se pudo generar la predicción')
      }
    }
  }

  const measurement = sensorData?.ultima_medicion
  const summary = sensorData?.resumen
  const rawReadings = sensorData?.historial || []
  const pronostico = sensorData?.pronostico || {}
  const estadoSensores = sensorData?.estado_sensores || {}
  const estimados = sensorData?.valores_estimados || {}

  // Un sensor "falló" si no envió dato, envió algo fuera de rango o se desconectó
  const sensorFallo = (v) => ['sin_dato', 'fuera_rango', 'sin_conexion'].includes(estadoSensores?.[v]?.estado)
  const ultimoValido = (v) => {
    for (let i = rawReadings.length - 1; i >= 0; i--) {
      if (rawReadings[i][v] !== null && rawReadings[i][v] !== undefined) return rawReadings[i][v]
    }
    return null
  }
  // Valor a mostrar en la tarjeta: estimado si el sensor falló, si no la última lectura válida
  const valorSensor = (v) => {
    if (sensorFallo(v) && estimados?.[v]) return estimados[v].valor
    return measurement?.[v] ?? ultimoValido(v)
  }

  // Ordenar rawReadings de más reciente a más antigua para la tabla
  const sortedReadings = [...rawReadings].sort((a, b) => new Date(b.fecha_hora) - new Date(a.fecha_hora))

  // Formatear lecturas para los gráficos (cronológico ascendente de izquierda a derecha)
  const chartData = [...sortedReadings].reverse().map((r) => ({
    ts: new Date(r.fecha_hora).getTime(),
    hora: formatTime(r.fecha_hora),
    pH: r.ph !== null && r.ph !== undefined ? Number(Number(r.ph).toFixed(2)) : null,
    Turbidez: r.turbidez !== null && r.turbidez !== undefined ? Number(Number(r.turbidez).toFixed(2)) : null,
    Temperatura: r.temperatura !== null && r.temperatura !== undefined ? Number(Number(r.temperatura).toFixed(2)) : null,
  }))

  const [currentPage, setCurrentPage] = useState(1)
  const [modalAforo, setModalAforo] = useState(null) // 'manual' | 'camara' | null
  const [modalPage, setModalPage] = useState(1)
  const [tableTab, setTableTab] = useState('sensores') // 'sensores' | 'manual' | 'camara'
  const itemsPerPage = 10

  const rawManualReadings = sensorData?.aforo_manual_registros || []
  const manualSummary = sensorData?.aforo_manual_resumen || {}
  const rawCameraReadings = sensorData?.aforo_camara_registros || []
  const cameraSummary = sensorData?.aforo_camara_resumen || {}

  // Ordenar de más reciente a más antigua
  const sortedManualReadings = [...rawManualReadings].sort(
    (a, b) => new Date(b.hora_entrada || b.creado_en) - new Date(a.hora_entrada || a.creado_en)
  )
  const sortedCameraReadings = [...rawCameraReadings].sort(
    (a, b) => new Date(b.fecha_hora || b.creado_en) - new Date(a.fecha_hora || a.creado_en)
  )

  // Datos para la tabla del dashboard según tab activo
  const currentTableList =
    tableTab === 'manual' ? sortedManualReadings :
    tableTab === 'camara' ? sortedCameraReadings :
    sortedReadings

  const totalPages = Math.ceil(currentTableList.length / itemsPerPage) || 1
  const paginatedList = currentTableList.slice((currentPage - 1) * itemsPerPage, currentPage * itemsPerPage)

  // Datos para el modal según aforo seleccionado
  const modalList = modalAforo === 'manual' ? sortedManualReadings : sortedCameraReadings
  const modalTotalPages = Math.ceil(modalList.length / itemsPerPage) || 1
  const paginatedModalList = modalList.slice((modalPage - 1) * itemsPerPage, modalPage * itemsPerPage)

  if (!jornadaDisponible) {
    return (
      <div className="flex h-[60vh] flex-col items-center justify-center rounded-2xl border border-slate-200 dark:border-[#313D4A] bg-white dark:bg-[#24303F] p-8 text-center shadow-sm">
        <div className="mb-4 flex h-16 w-16 items-center justify-center rounded-full bg-blue-50 dark:bg-blue-900/20 text-blue-500">
          <svg width="32" height="32" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
            <path d="M12 8V12L15 15M21 12C21 16.9706 16.9706 21 12 21C7.02944 21 3 16.9706 3 12C3 7.02944 7.02944 3 12 3C16.9706 3 21 7.02944 21 12Z" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"/>
          </svg>
        </div>
        <h3 className="mb-2 text-2xl font-bold text-slate-800 dark:text-white">No hay una jornada disponible</h3>
        <p className="max-w-md text-slate-500 dark:text-slate-400">
          Actualmente no hay ninguna jornada iniciada para el día de hoy. Los sensores comenzarán a registrar datos una vez que se inicie una nueva jornada.
        </p>
      </div>
    )
  }

  const sensorConfig = {
    ph: { 
      title: 'Monitoreo de pH', 
      color: '#2563eb', 
      unit: '', 
      dataKey: 'pH',
      minOpt: 7.0, 
      maxOpt: 7.6 
    },
    turbidez: { 
      title: 'Monitoreo de Turbidez', 
      color: '#ea580c', 
      unit: 'NTU', 
      dataKey: 'Turbidez',
      maxOpt: 5.0 
    },
    temperatura: { 
      title: 'Monitoreo de Temperatura', 
      color: '#10b981', 
      unit: '°C', 
      dataKey: 'Temperatura',
      minOpt: 24, 
      maxOpt: 30 
    },
  }

  // Combinar lecturas reales + pronóstico del sensor seleccionado
  const cfgSel = sensorConfig[selectedSensor]
  const seriePron = pronostico?.[selectedSensor] || []
  const puntosReales = chartData.map((p) => ({ ...p }))
  const ultimoReal = [...puntosReales].reverse().find((p) => p[cfgSel.dataKey] !== null)
  if (ultimoReal && seriePron.length) {
    // Ancla: el pronóstico arranca en la última lectura real para que la línea sea continua
    ultimoReal.Pronostico = ultimoReal[cfgSel.dataKey]
    ultimoReal.Rango = [ultimoReal[cfgSel.dataKey], ultimoReal[cfgSel.dataKey]]
  }
  const puntosPron = seriePron.map((p) => ({
    ts: new Date(p.fecha_hora).getTime(),
    hora: formatTime(p.fecha_hora),
    Pronostico: Number(Number(p.valor).toFixed(2)),
    Rango: [Number(Number(p.inferior).toFixed(2)), Number(Number(p.superior).toFixed(2))],
  }))
  const chartCombinado = [...puntosReales, ...puntosPron].sort((a, b) => a.ts - b.ts)
  const hayPronostico = puntosPron.length > 0

  return (
    <>
      {/* BANNER EN VIVO DE DOSIFICACIÓN (BOMBA Y ELECTROVÁLVULA) */}
      <DosificacionMonitor onCambioEstado={() => loadSensorData()} />

      {/* TARJETAS INTERACTIVAS */}
      <div className="grid grid-cols-1 gap-5 md:grid-cols-2 lg:grid-cols-3 xl:grid-cols-5">
        
        {/* pH Card */}
        <div 
          onClick={() => setSelectedSensor('ph')}
          className={`cursor-pointer rounded-2xl border p-5 shadow-sm transition-all ${selectedSensor === 'ph' ? 'border-blue-500 ring-2 ring-blue-500/20 bg-blue-50/20 dark:bg-blue-900/10' : 'border-slate-200 dark:border-[#313D4A] bg-white dark:bg-[#24303F] hover:border-blue-300'}`}
        >
          <div className="mb-3 flex h-10 w-10 items-center justify-center rounded-lg bg-blue-50 dark:bg-blue-900/20 text-blue-600 dark:text-blue-400 text-lg font-bold">
            pH
          </div>
          <div className="flex items-end justify-between">
            <div>
              <span className="text-xs font-medium text-slate-500 dark:text-slate-400">Sensor de pH</span>
              <h4 className="mt-1 text-2xl font-bold text-slate-800 dark:text-white flex items-baseline gap-1.5">
                {formatValue(valorSensor('ph'))}
                {sensorFallo('ph') && (
                  <span className="text-xs font-semibold text-amber-500" title="Valor estimado por falla de sensor">~est.</span>
                )}
              </h4>
            </div>
            <span className={`rounded-full px-2 py-0.5 text-[10px] font-semibold ${
              sensorFallo('ph')
                ? 'bg-amber-50 dark:bg-amber-900/20 text-amber-600 dark:text-amber-400'
                : phState(valorSensor('ph')) === 'normal'
                ? 'bg-emerald-50 dark:bg-emerald-900/20 text-emerald-600 dark:text-emerald-400'
                : 'bg-red-50 dark:bg-red-900/20 text-red-600 dark:text-red-400'
            }`}>
              {sensorFallo('ph') ? 'Estimado' : phState(valorSensor('ph')) === 'normal' ? 'Óptimo' : 'Alerta'}
            </span>
          </div>
        </div>

        {/* Turbidez Card */}
        <div 
          onClick={() => setSelectedSensor('turbidez')}
          className={`cursor-pointer rounded-2xl border p-5 shadow-sm transition-all ${selectedSensor === 'turbidez' ? 'border-orange-500 ring-2 ring-orange-500/20 bg-orange-50/20 dark:bg-orange-900/10' : 'border-slate-200 dark:border-[#313D4A] bg-white dark:bg-[#24303F] hover:border-orange-300'}`}
        >
          <div className="mb-3 flex h-10 w-10 items-center justify-center rounded-lg bg-orange-50 dark:bg-orange-900/20 text-orange-600 dark:text-orange-400">
            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
              <path d="M12 22C17.5228 22 22 17.5228 22 12C22 6.47715 17.5228 2 12 2C6.47715 2 2 6.47715 2 12C2 17.5228 6.47715 22 12 22Z" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"/>
              <path d="M8 14C8 14 9.5 16 12 16C14.5 16 16 14 16 14" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"/>
            </svg>
          </div>
          <div className="flex items-end justify-between">
            <div>
              <span className="text-xs font-medium text-slate-500 dark:text-slate-400">Sensor Turbidez</span>
              <h4 className="mt-1 text-2xl font-bold text-slate-800 dark:text-white flex items-baseline gap-1.5">
                {formatValue(valorSensor('turbidez'))} <span className="text-xs font-medium text-slate-500 dark:text-slate-400">NTU</span>
                {sensorFallo('turbidez') && (
                  <span className="text-xs font-semibold text-amber-500" title="Valor estimado por falla de sensor">~est.</span>
                )}
              </h4>
            </div>
            <span className={`rounded-full px-2 py-0.5 text-[10px] font-semibold ${
              sensorFallo('turbidez')
                ? 'bg-amber-50 dark:bg-amber-900/20 text-amber-600 dark:text-amber-400'
                : turbidityState(valorSensor('turbidez')) === 'normal'
                ? 'bg-emerald-50 dark:bg-emerald-900/20 text-emerald-600 dark:text-emerald-400'
                : 'bg-red-50 dark:bg-red-900/20 text-red-600 dark:text-red-400'
            }`}>
              {sensorFallo('turbidez') ? 'Estimado' : turbidityState(valorSensor('turbidez')) === 'normal' ? 'Limpio' : 'Alerta'}
            </span>
          </div>
        </div>

        {/* Temperatura Card */}
        <div 
          onClick={() => setSelectedSensor('temperatura')}
          className={`cursor-pointer rounded-2xl border p-5 shadow-sm transition-all ${selectedSensor === 'temperatura' ? 'border-emerald-500 ring-2 ring-emerald-500/20 bg-emerald-50/20 dark:bg-emerald-900/10' : 'border-slate-200 dark:border-[#313D4A] bg-white dark:bg-[#24303F] hover:border-emerald-300'}`}
        >
          <div className="mb-3 flex h-10 w-10 items-center justify-center rounded-lg bg-emerald-50 dark:bg-emerald-900/20 text-emerald-600 dark:text-emerald-400">
            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
              <path d="M14 14.76V3.5C14 2.67157 13.3284 2 12.5 2C11.6716 2 11 2.67157 11 3.5V14.76C9.20914 15.6318 8 17.5255 8 19.5C8 22.5376 10.0147 24 12.5 24C14.9853 24 17 22.5376 17 19.5C17 17.5255 15.7909 15.6318 14 14.76Z" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"/>
            </svg>
          </div>
          <div className="flex items-end justify-between">
            <div>
              <span className="text-xs font-medium text-slate-500 dark:text-slate-400">Sensor Temperatura</span>
              <h4 className="mt-1 text-2xl font-bold text-slate-800 dark:text-white flex items-baseline gap-1.5">
                {formatValue(valorSensor('temperatura'))} <span className="text-xs font-medium text-slate-500 dark:text-slate-400">°C</span>
                {sensorFallo('temperatura') && (
                  <span className="text-xs font-semibold text-amber-500" title="Valor estimado por falla de sensor">~est.</span>
                )}
              </h4>
            </div>
            {sensorFallo('temperatura') && (
              <span className="rounded-full bg-amber-50 dark:bg-amber-900/20 px-2 py-0.5 text-[10px] font-semibold text-amber-600 dark:text-amber-400">
                Estimado
              </span>
            )}
          </div>
        </div>

        {/* Aforo Manual Card */}
        <div 
          onClick={() => { setModalAforo('manual'); setModalPage(1); }}
          className="group cursor-pointer rounded-2xl border border-slate-200 dark:border-[#313D4A] bg-white dark:bg-[#24303F] p-5 shadow-sm transition-all hover:border-indigo-400 dark:hover:border-indigo-500 hover:shadow-md"
          title="Haz clic para ver todos los registros de taquilla del día"
        >
          <div className="mb-3 flex h-10 w-10 items-center justify-center rounded-lg bg-indigo-50 dark:bg-indigo-900/20 text-indigo-600 dark:text-indigo-400 group-hover:scale-105 transition-transform">
            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
              <path d="M17 21V19C17 17.9391 16.5786 16.9217 15.8284 16.1716C15.0783 15.4214 14.0609 15 13 15H5C3.93913 15 2.92172 15.4214 2.17157 16.1716C1.42143 16.9217 1 17.9391 1 19V21" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"/>
              <path d="M9 11C11.2091 11 13 9.20914 13 7C13 4.79086 11.2091 3 9 3C6.79086 3 5 4.79086 5 7C5 9.20914 6.79086 11 9 11Z" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"/>
            </svg>
          </div>
          <div className="flex items-end justify-between">
            <div>
              <span className="text-xs font-medium text-slate-500 dark:text-slate-400">Aforo Manual</span>
              <h4 className="mt-1 text-2xl font-bold text-slate-800 dark:text-white">
                {sensorData?.aforo_manual ?? sensorData?.personas_hoy ?? summary?.total_personas ?? '0'}
              </h4>
            </div>
            <span className="rounded-full bg-blue-50 dark:bg-blue-900/20 px-2 py-0.5 text-[10px] font-semibold text-blue-600 dark:text-blue-400">
              Taquilla
            </span>
          </div>
          <div className="mt-3 flex items-center justify-between border-t border-slate-100 dark:border-[#313D4A] pt-2.5 text-xs font-semibold text-indigo-600 dark:text-indigo-400 group-hover:text-indigo-700 dark:group-hover:text-indigo-300">
            <span>Ver registros ({rawManualReadings.length})</span>
            <svg className="w-3.5 h-3.5 transition-transform group-hover:translate-x-0.5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2.5" d="M9 5l7 7-7 7" />
            </svg>
          </div>
        </div>

        {/* Aforo Cámara Card */}
        <div 
          onClick={() => { setModalAforo('camara'); setModalPage(1); }}
          className="group cursor-pointer rounded-2xl border border-slate-200 dark:border-[#313D4A] bg-white dark:bg-[#24303F] p-5 shadow-sm transition-all hover:border-purple-400 dark:hover:border-purple-500 hover:shadow-md"
          title="Haz clic para ver todos los registros de la cámara del día"
        >
          <div className="mb-3 flex h-10 w-10 items-center justify-center rounded-lg bg-purple-50 dark:bg-purple-900/20 text-purple-600 dark:text-purple-400 group-hover:scale-105 transition-transform">
            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
              <path d="M15 10L21 6V18L15 14M4 18H13C14.1046 18 15 17.1046 15 16V8C15 6.89543 14.1046 6 13 6H4C2.89543 6 2 6.89543 2 8V16C2 17.1046 2.89543 18 4 18Z" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"/>
            </svg>
          </div>
          <div className="flex items-end justify-between">
            <div>
              <span className="text-xs font-medium text-slate-500 dark:text-slate-400">Aforo Cámara</span>
              <h4 className="mt-1 text-2xl font-bold text-slate-800 dark:text-white">
                {sensorData?.aforo_camara ?? '0'}
              </h4>
            </div>
            <span className="rounded-full bg-purple-50 dark:bg-purple-900/20 px-2 py-0.5 text-[10px] font-semibold text-purple-600 dark:text-purple-400">
              Cámara IA
            </span>
          </div>
          <div className="mt-3 flex items-center justify-between border-t border-slate-100 dark:border-[#313D4A] pt-2.5 text-xs font-semibold text-purple-600 dark:text-purple-400 group-hover:text-purple-700 dark:group-hover:text-purple-300">
            <span>Ver registros ({rawCameraReadings.length})</span>
            <svg className="w-3.5 h-3.5 transition-transform group-hover:translate-x-0.5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2.5" d="M9 5l7 7-7 7" />
            </svg>
          </div>
        </div>

      </div>

      {/* PREDICCIÓN LSTM DE DOSIFICACIÓN */}
      <PrediccionPanel
        prediccion={sensorData?.prediccion}
        detalle={sensorData?.prediccion_detalle}
        dosisAplicadas={sensorData?.dosis_aplicadas}
        onPredecir={predecirAhora}
        onDosificar={loadSensorData}
      />

      {/* BOTONES DE SELECCIÓN DE SENSOR */}
      <div className="mt-6 flex flex-wrap items-center justify-between gap-4 rounded-2xl border border-slate-200 dark:border-[#313D4A] bg-white dark:bg-[#24303F] p-4 shadow-sm">
        <div className="flex flex-wrap items-center gap-2">
          <span className="text-sm font-bold text-slate-700 dark:text-slate-200 mr-2">Ver Gráfico de:</span>
          
          <button
            onClick={() => setSelectedSensor('ph')}
            className={`rounded-xl px-4 py-2 text-sm font-semibold transition-all ${selectedSensor === 'ph' ? 'bg-blue-600 text-white shadow-md' : 'bg-slate-100 dark:bg-slate-800 text-slate-600 dark:text-slate-300 hover:bg-slate-200'}`}
          >
            💧 pH
          </button>
          
          <button
            onClick={() => setSelectedSensor('turbidez')}
            className={`rounded-xl px-4 py-2 text-sm font-semibold transition-all ${selectedSensor === 'turbidez' ? 'bg-orange-600 text-white shadow-md' : 'bg-slate-100 dark:bg-slate-800 text-slate-600 dark:text-slate-300 hover:bg-slate-200'}`}
          >
            🌊 Turbidez
          </button>
          
          <button
            onClick={() => setSelectedSensor('temperatura')}
            className={`rounded-xl px-4 py-2 text-sm font-semibold transition-all ${selectedSensor === 'temperatura' ? 'bg-emerald-600 text-white shadow-md' : 'bg-slate-100 dark:bg-slate-800 text-slate-600 dark:text-slate-300 hover:bg-slate-200'}`}
          >
            🌡️ Temperatura
          </button>
        </div>

        <div className="flex items-center gap-3">
          <button
            onClick={() => setShowReportModal(true)}
            className="flex items-center gap-2 bg-gradient-to-r from-blue-600 to-indigo-600 hover:from-blue-700 hover:to-indigo-700 text-white px-3.5 py-1.5 rounded-xl text-xs font-bold transition-all shadow-sm hover:shadow cursor-pointer"
          >
            <svg className="w-3.5 h-3.5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M12 10v6m0 0l-3-3m3 3l3-3m2 8H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z" />
            </svg>
            <span>Generar Reporte (PDF)</span>
          </button>

          <span className="flex items-center gap-1.5 rounded-full bg-emerald-50 dark:bg-emerald-900/20 px-3 py-1 text-xs font-semibold text-emerald-600 dark:text-emerald-400">
            <span className="h-2 w-2 rounded-full bg-emerald-500 animate-pulse"></span> Lecturas en tiempo real
          </span>
        </div>
      </div>

      {/* SECCIÓN DE GRÁFICO INDIVIDUAL POR SENSOR */}
      <div className="mt-6 grid grid-cols-1 gap-6 xl:grid-cols-3">
        
        <div className="rounded-2xl border border-slate-200 dark:border-[#313D4A] bg-white dark:bg-[#24303F] p-7 shadow-sm xl:col-span-2">
          <div className="mb-6 flex flex-wrap items-center justify-between gap-2">
            <div>
              <h4 className="text-xl font-bold text-slate-800 dark:text-white flex items-center gap-3">
                {sensorConfig[selectedSensor]?.title}
                {hayPronostico && (
                  <span className="rounded-full bg-violet-50 dark:bg-violet-900/20 px-3 py-1 text-xs font-semibold text-violet-600 dark:text-violet-300">
                    -- Pronóstico a 20:00
                  </span>
                )}
              </h4>
              <p className="text-sm font-medium text-slate-500 dark:text-slate-400">
                {`Historial real (línea continua) y tendencia estimada hasta el cierre (línea punteada)`}
              </p>
            </div>
          </div>

          <div className="h-80 w-full">
            {chartCombinado.length > 0 ? (
              <ResponsiveContainer width="100%" height="100%">
                <ComposedChart data={chartCombinado} margin={{ top: 15, right: 30, left: 0, bottom: 5 }}>
                  <CartesianGrid strokeDasharray="3 3" stroke="#e2e8f0" opacity={0.6} />
                  <XAxis dataKey="hora" stroke="#64748b" fontSize={11} />
                  <YAxis 
                    domain={[(dataMin) => Math.floor((dataMin - 0.2) * 10) / 10, (dataMax) => Math.ceil((dataMax + 0.2) * 10) / 10]} 
                    stroke={sensorConfig[selectedSensor].color} 
                    fontSize={11} 
                  />
                  <Tooltip contentStyle={{ backgroundColor: '#0f172a', borderRadius: '8px', border: 'none', color: '#fff' }} />
                  <Legend />
                  
                  {sensorConfig[selectedSensor].minOpt && (
                    <ReferenceLine y={sensorConfig[selectedSensor].minOpt} label={{ value: 'Min Óptimo (7.0)', fill: '#10b981', fontSize: 10 }} stroke="#10b981" strokeDasharray="4 4" />
                  )}
                  {sensorConfig[selectedSensor].maxOpt && (
                    <ReferenceLine y={sensorConfig[selectedSensor].maxOpt} label={{ value: 'Max Óptimo (7.6)', fill: '#10b981', fontSize: 10 }} stroke="#10b981" strokeDasharray="4 4" />
                  )}

                  {/* Banda de confianza para el pronóstico */}
                  <Area
                    type="linear"
                    dataKey="Rango"
                    stroke="none"
                    fill={sensorConfig[selectedSensor].color}
                    fillOpacity={0.12}
                    name="Rango de confianza (95%)"
                  />
                  
                  {/* Línea real */}
                  <Line 
                    type="linear" 
                    name={`${sensorConfig[selectedSensor].dataKey} Real`}
                    dataKey={sensorConfig[selectedSensor].dataKey} 
                    stroke={sensorConfig[selectedSensor].color} 
                    strokeWidth={3} 
                    dot={{ r: 4, fill: sensorConfig[selectedSensor].color, strokeWidth: 1.5, stroke: '#fff' }}
                    activeDot={{ r: 6 }}
                    connectNulls={false}
                  />

                  {/* Línea punteada de pronóstico */}
                  <Line 
                    type="linear" 
                    name={`${sensorConfig[selectedSensor].dataKey} Pronosticado`}
                    dataKey="Pronostico" 
                    stroke={sensorConfig[selectedSensor].color} 
                    strokeWidth={2.5} 
                    strokeDasharray="5 5"
                    dot={{ r: 3, fill: '#fff', strokeWidth: 2, stroke: sensorConfig[selectedSensor].color }}
                    activeDot={{ r: 5 }}
                    connectNulls={true}
                  />
                </ComposedChart>
              </ResponsiveContainer>
            ) : (
              <div className="flex h-full items-center justify-center text-sm text-slate-400">
                Esperando primeras lecturas del sensor...
              </div>
            )}
          </div>
        </div>

        {/* Alertas y Acciones en Vivo */}
        <div className="rounded-2xl border border-slate-200 dark:border-[#313D4A] bg-white dark:bg-[#24303F] p-7 shadow-sm xl:col-span-1">
          <div className="mb-6 flex items-center justify-between">
            <h4 className="text-xl font-bold text-slate-800 dark:text-white flex items-center gap-2">
              Alertas en Vivo
              {sensorData?.alertas?.some(a => a.tipo === 'action') && (
                <span className="flex h-2.5 w-2.5 rounded-full bg-blue-500 animate-ping"></span>
              )}
            </h4>
          </div>

          <div className="flex flex-col gap-4">
            {sensorData?.alertas?.length ? sensorData.alertas.map((alert, index) => {
              const esAccion = alert.tipo === 'action';
              const esOk = alert.tipo === 'ok';
              
              return (
                <div 
                  className={`flex flex-col gap-3 rounded-lg border p-4 ${
                    esOk ? 'border-emerald-100 dark:border-emerald-900/30 bg-emerald-50/50 dark:bg-emerald-900/10' : 
                    esAccion ? 'border-blue-200 dark:border-blue-900/50 bg-blue-50 dark:bg-blue-900/20 shadow-sm' : 
                    'border-red-100 dark:border-red-900/30 bg-red-50/50 dark:bg-red-900/10'
                  }`} 
                  key={index}
                >
                  <div className="flex items-start gap-3">
                    <div className={`flex h-8 w-8 flex-shrink-0 items-center justify-center rounded-full ${
                      esOk ? 'bg-emerald-100 dark:bg-emerald-900/50 text-emerald-600 dark:text-emerald-400' : 
                      esAccion ? 'bg-blue-100 dark:bg-blue-900/50 text-blue-600 dark:text-blue-400' : 
                      'bg-red-100 dark:bg-red-900/50 text-red-600 dark:text-red-400'
                    }`}>
                      {esOk ? (
                        <svg className="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24" xmlns="http://www.w3.org/2000/svg"><path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M5 13l4 4L19 7"></path></svg>
                      ) : esAccion ? (
                        <svg className="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24" xmlns="http://www.w3.org/2000/svg"><path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M13 10V3L4 14h7v7l9-11h-7z"></path></svg>
                      ) : (
                        <svg className="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24" xmlns="http://www.w3.org/2000/svg"><path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M12 9v2m0 4h.01m-6.938 4h13.856c1.54 0 2.502-1.667 1.732-3L13.732 4c-.77-1.333-2.694-1.333-3.464 0L3.34 16c-.77 1.333.192 3 1.732 3z"></path></svg>
                      )}
                    </div>
                    <p className={`text-sm font-medium leading-relaxed ${
                      esOk ? 'text-emerald-800 dark:text-emerald-400' : 
                      esAccion ? 'text-blue-900 dark:text-blue-300' : 
                      'text-red-800 dark:text-red-400'
                    }`}>
                      {alert.msg}
                    </p>
                  </div>
                  
                  {esAccion && (() => {
                    const infoLitros = calcularLitrosSolucion(alert.quimico, alert.cantidad)
                    return (
                      <button
                        onClick={async () => {
                          try {
                            await monitoringApi.post('/api/dosificacion/iniciar', { 
                              quimico: alert.quimico, 
                              cantidad_g: alert.cantidad,
                              tipo: 'parcial'
                            });
                            await loadSensorData();
                          } catch (e) {
                            if (showError) showError('Error al activar la dosificación');
                          }
                        }}
                        className="mt-2 flex w-full items-center justify-between gap-2 rounded-xl bg-gradient-to-r from-blue-600 to-violet-600 px-4 py-2 text-sm font-semibold text-white shadow-md transition-all hover:-translate-y-0.5 hover:shadow-lg focus:outline-none focus:ring-2 focus:ring-blue-500 focus:ring-offset-2"
                      >
                        <span>Activar Dosis ({alert.cantidad}g → {infoLitros.litros} L)</span>
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
                          <path d="M5 12h14M12 5l7 7-7 7" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"/>
                        </svg>
                      </button>
                    )
                  })()}
                </div>
              );
            }) : (
              <div className="flex items-center gap-3 rounded-lg border border-slate-100 dark:border-[#313D4A] bg-slate-50 dark:bg-[#1A222C] p-4">
                <p className="text-sm font-medium text-slate-500 dark:text-slate-400">Sin alertas hoy.</p>
              </div>
            )}
          </div>
        </div>

      </div>

      {/* TABLA CON PAGINACIÓN DE 10 REGISTROS Y SELECTOR DE VISTA */}
      <div className="mt-6">
        <div className="rounded-2xl border border-slate-200 dark:border-[#313D4A] bg-white dark:bg-[#24303F] p-7 shadow-sm">
          
          {/* SELECTOR DE PESTAÑAS DE HISTORIAL */}
          <div className="mb-6 flex flex-wrap items-center justify-between gap-4 border-b border-slate-100 dark:border-[#313D4A] pb-5">
            <div className="flex flex-wrap items-center gap-2">
              <button
                onClick={() => { setTableTab('sensores'); setCurrentPage(1); }}
                className={`flex items-center gap-2 rounded-xl px-4 py-2.5 text-sm font-bold transition-all ${
                  tableTab === 'sensores'
                    ? 'bg-blue-600 text-white shadow-md shadow-blue-500/20'
                    : 'bg-slate-100 dark:bg-slate-800 text-slate-600 dark:text-slate-300 hover:bg-slate-200 dark:hover:bg-slate-700'
                }`}
              >
                <span>💧 Sensores Físicos</span>
                <span className={`rounded-full px-2 py-0.5 text-xs font-semibold ${tableTab === 'sensores' ? 'bg-white/20 text-white' : 'bg-slate-200 dark:bg-slate-700 text-slate-700 dark:text-slate-300'}`}>
                  {sortedReadings.length}
                </span>
              </button>

              <button
                onClick={() => { setTableTab('manual'); setCurrentPage(1); }}
                className={`flex items-center gap-2 rounded-xl px-4 py-2.5 text-sm font-bold transition-all ${
                  tableTab === 'manual'
                    ? 'bg-indigo-600 text-white shadow-md shadow-indigo-500/20'
                    : 'bg-slate-100 dark:bg-slate-800 text-slate-600 dark:text-slate-300 hover:bg-slate-200 dark:hover:bg-slate-700'
                }`}
              >
                <span>👥 Aforo Manual (Taquilla)</span>
                <span className={`rounded-full px-2 py-0.5 text-xs font-semibold ${tableTab === 'manual' ? 'bg-white/20 text-white' : 'bg-slate-200 dark:bg-slate-700 text-slate-700 dark:text-slate-300'}`}>
                  {sortedManualReadings.length}
                </span>
              </button>

              <button
                onClick={() => { setTableTab('camara'); setCurrentPage(1); }}
                className={`flex items-center gap-2 rounded-xl px-4 py-2.5 text-sm font-bold transition-all ${
                  tableTab === 'camara'
                    ? 'bg-purple-600 text-white shadow-md shadow-purple-500/20'
                    : 'bg-slate-100 dark:bg-slate-800 text-slate-600 dark:text-slate-300 hover:bg-slate-200 dark:hover:bg-slate-700'
                }`}
              >
                <span>📷 Aforo Cámara (IA)</span>
                <span className={`rounded-full px-2 py-0.5 text-xs font-semibold ${tableTab === 'camara' ? 'bg-white/20 text-white' : 'bg-slate-200 dark:bg-slate-700 text-slate-700 dark:text-slate-300'}`}>
                  {sortedCameraReadings.length}
                </span>
              </button>

              <button
                onClick={() => setShowReportModal(true)}
                className="flex items-center gap-2 rounded-xl px-4 py-2.5 text-sm font-bold bg-gradient-to-r from-blue-600 to-indigo-600 hover:from-blue-700 hover:to-indigo-700 text-white shadow-md shadow-blue-500/20 transition-all cursor-pointer"
              >
                <span>📊 Generar Reporte / Exportar PDF</span>
              </button>
            </div>

            {/* BOTÓN RÁPIDO PARA ABRIR EL MODAL COMPLETO */}
            {(tableTab === 'manual' || tableTab === 'camara') && (
              <button
                onClick={() => { setModalAforo(tableTab); setModalPage(1); }}
                className="inline-flex items-center gap-1.5 rounded-xl border border-slate-200 dark:border-slate-700 bg-slate-50 dark:bg-slate-800 px-3.5 py-2 text-xs font-bold text-slate-700 dark:text-slate-200 hover:bg-slate-100 dark:hover:bg-slate-700 transition-all shadow-sm"
              >
                <svg className="w-4 h-4 text-blue-500" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M4 8V4m0 0h4M4 4l5 5m11-1V4m0 0h-4m4 0l-5 5M4 16v4m0 0h4m-4 0l5-5m11 5l-5-5m5 5v-4m0 4h-4" />
                </svg>
                <span>Abrir en Vista Completa</span>
              </button>
            )}
          </div>

          <div className="mb-6 flex flex-wrap items-center justify-between gap-4">
            <div>
              <h4 className="text-xl font-bold text-slate-800 dark:text-white">
                {tableTab === 'sensores' && 'Historial de Lecturas Registradas de Sensores'}
                {tableTab === 'manual' && 'Historial de Ingresos Registrados en Taquilla'}
                {tableTab === 'camara' && 'Historial de Conteo Registrado por Cámara Inteligente'}
              </h4>
              <p className="text-sm font-medium text-slate-500 dark:text-slate-400">
                Mostrando {currentTableList.length > 0 ? (currentPage - 1) * itemsPerPage + 1 : 0} - {Math.min(currentPage * itemsPerPage, currentTableList.length)} de {currentTableList.length} registros del día
              </p>
            </div>

            {/* CONTROLES DE PAGINACIÓN CON FLECHAS */}
            {currentTableList.length > 0 && (
              <div className="flex items-center gap-3">
                <button
                  onClick={() => setCurrentPage((prev) => Math.max(prev - 1, 1))}
                  disabled={currentPage === 1}
                  className="flex h-9 w-9 items-center justify-center rounded-xl border border-slate-200 dark:border-slate-700 bg-slate-50 dark:bg-slate-800 text-slate-600 dark:text-slate-300 transition-all hover:bg-slate-100 dark:hover:bg-slate-700 disabled:opacity-40 disabled:cursor-not-allowed"
                  title="Página anterior"
                >
                  <svg width="18" height="18" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
                    <path d="M15 19L8 12L15 5" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"/>
                  </svg>
                </button>

                <span className="text-sm font-semibold text-slate-700 dark:text-slate-300">
                  Página {currentPage} de {totalPages}
                </span>

                <button
                  onClick={() => setCurrentPage((prev) => Math.min(prev + 1, totalPages))}
                  disabled={currentPage === totalPages}
                  className="flex h-9 w-9 items-center justify-center rounded-xl border border-slate-200 dark:border-slate-700 bg-slate-50 dark:bg-slate-800 text-slate-600 dark:text-slate-300 transition-all hover:bg-slate-100 dark:hover:bg-slate-700 disabled:opacity-40 disabled:cursor-not-allowed"
                  title="Página siguiente"
                >
                  <svg width="18" height="18" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
                    <path d="M9 5L16 12L9 19" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"/>
                  </svg>
                </button>
              </div>
            )}
          </div>

          <div className="max-w-full overflow-x-auto">
            {/* TABLA 1: SENSORES FÍSICOS */}
            {tableTab === 'sensores' && (
              <table className="w-full table-auto">
                <thead>
                  <tr className="border-b border-slate-200 dark:border-[#313D4A] text-left">
                    <th className="py-3 pr-4 text-xs font-semibold text-slate-500 dark:text-slate-400 uppercase tracking-wide">HORA</th>
                    <th className="py-3 px-4 text-xs font-semibold text-slate-500 dark:text-slate-400 uppercase tracking-wide">pH</th>
                    <th className="py-3 px-4 text-xs font-semibold text-slate-500 dark:text-slate-400 uppercase tracking-wide">TURBIDEZ (NTU)</th>
                    <th className="py-3 px-4 text-xs font-semibold text-slate-500 dark:text-slate-400 uppercase tracking-wide">TEMPERATURA (°C)</th>
                    <th className="py-3 pl-4 text-xs font-semibold text-slate-500 dark:text-slate-400 uppercase tracking-wide text-right">ORIGEN</th>
                  </tr>
                </thead>
                <tbody>
                  {paginatedList.map((reading, index) => {
                    const esPredicha = reading.origen === 'predicha'
                    return (
                    <tr key={index} className="border-b border-slate-100 dark:border-[#313D4A] last:border-0 hover:bg-slate-50 dark:hover:bg-[#313D4A] transition-colors">
                      <td className="py-3 pr-4 text-sm font-medium text-slate-700 dark:text-slate-300">
                        {formatTime(reading.fecha_hora)}
                      </td>
                      <td className="py-3 px-4 text-sm font-medium text-slate-800 dark:text-slate-200">
                        {formatValue(reading.ph)}
                      </td>
                      <td className="py-3 px-4 text-sm font-medium text-slate-800 dark:text-slate-200">
                        {formatValue(reading.turbidez)} NTU
                      </td>
                      <td className="py-3 px-4 text-sm font-bold text-slate-800 dark:text-slate-200">
                        {formatValue(reading.temperatura)} °C
                      </td>
                      <td className="py-3 pl-4 text-right">
                        {esPredicha ? (
                          <span
                            title="Registrada automáticamente por predicción al no recibirse lectura de sensores en esta hora"
                            className="inline-flex items-center gap-1 rounded-full bg-amber-50 dark:bg-amber-900/20 px-2.5 py-0.5 text-[11px] font-semibold text-amber-700 dark:text-amber-300 border border-amber-200 dark:border-amber-800/60"
                          >
                            Predicha
                          </span>
                        ) : (
                          <span className="inline-flex items-center gap-1 rounded-full bg-emerald-50 dark:bg-emerald-900/20 px-2.5 py-0.5 text-[11px] font-semibold text-emerald-700 dark:text-emerald-300 border border-emerald-200/70 dark:border-emerald-800/50">
                            Sensor
                          </span>
                        )}
                      </td>
                    </tr>
                    )
                  })}
                  {paginatedList.length === 0 && (
                    <tr>
                      <td colSpan="5" className="py-8 text-center text-sm text-slate-500 dark:text-slate-400">
                        No hay lecturas de sensores registradas en la jornada de hoy.
                      </td>
                    </tr>
                  )}
                </tbody>
              </table>
            )}

            {/* TABLA 2: AFORO MANUAL (TAQUILLA) */}
            {tableTab === 'manual' && (
              <table className="w-full table-auto">
                <thead>
                  <tr className="border-b border-slate-200 dark:border-[#313D4A] text-left">
                    <th className="py-3 pr-4 text-xs font-semibold text-slate-500 dark:text-slate-400 uppercase tracking-wide">HORA ENTRADA</th>
                    <th className="py-3 px-4 text-xs font-semibold text-slate-500 dark:text-slate-400 uppercase tracking-wide text-center">TOTAL PERSONAS</th>
                    <th className="py-3 px-4 text-xs font-semibold text-slate-500 dark:text-slate-400 uppercase tracking-wide text-center">TARIFA 15 BS</th>
                    <th className="py-3 px-4 text-xs font-semibold text-slate-500 dark:text-slate-400 uppercase tracking-wide text-center">TARIFA 20 BS</th>
                    <th className="py-3 px-4 text-xs font-semibold text-slate-500 dark:text-slate-400 uppercase tracking-wide text-right">TOTAL RECAUDADO</th>
                    <th className="py-3 pl-4 text-xs font-semibold text-slate-500 dark:text-slate-400 uppercase tracking-wide">OBSERVACIONES</th>
                  </tr>
                </thead>
                <tbody>
                  {paginatedList.map((reg, index) => (
                    <tr key={reg.id_registro || index} className="border-b border-slate-100 dark:border-[#313D4A] last:border-0 hover:bg-slate-50 dark:hover:bg-[#313D4A] transition-colors">
                      <td className="py-3 pr-4 text-sm font-semibold text-slate-700 dark:text-slate-300">
                        {formatTime(reg.hora_entrada || reg.creado_en)}
                      </td>
                      <td className="py-3 px-4 text-sm text-center">
                        <span className="inline-flex items-center justify-center rounded-full bg-indigo-50 dark:bg-indigo-900/30 px-3 py-0.5 text-xs font-bold text-indigo-700 dark:text-indigo-300 border border-indigo-200 dark:border-indigo-800">
                          {reg.total_personas} pers.
                        </span>
                      </td>
                      <td className="py-3 px-4 text-sm font-medium text-slate-700 dark:text-slate-300 text-center">
                        {reg.cantidad_tarifa_15 ?? 0}
                      </td>
                      <td className="py-3 px-4 text-sm font-medium text-slate-700 dark:text-slate-300 text-center">
                        {reg.cantidad_tarifa_20 ?? 0}
                      </td>
                      <td className="py-3 px-4 text-sm font-bold text-emerald-600 dark:text-emerald-400 text-right">
                        Bs. {Number(reg.total_recaudado ?? 0).toFixed(2)}
                      </td>
                      <td className="py-3 pl-4 text-sm text-slate-500 dark:text-slate-400 italic">
                        {reg.observaciones || '—'}
                      </td>
                    </tr>
                  ))}
                  {paginatedList.length === 0 && (
                    <tr>
                      <td colSpan="6" className="py-8 text-center text-sm text-slate-500 dark:text-slate-400">
                        No se han registrado ingresos manuales de taquilla en la jornada de hoy.
                      </td>
                    </tr>
                  )}
                </tbody>
              </table>
            )}

            {/* TABLA 3: AFORO CÁMARA (IA) */}
            {tableTab === 'camara' && (
              <table className="w-full table-auto">
                <thead>
                  <tr className="border-b border-slate-200 dark:border-[#313D4A] text-left">
                    <th className="py-3 pr-4 text-xs font-semibold text-slate-500 dark:text-slate-400 uppercase tracking-wide">HORA DE CAPTURA</th>
                    <th className="py-3 px-4 text-xs font-semibold text-slate-500 dark:text-slate-400 uppercase tracking-wide text-center">PERSONAS DETECTADAS</th>
                    <th className="py-3 px-4 text-xs font-semibold text-slate-500 dark:text-slate-400 uppercase tracking-wide text-center">NIVEL DE AFLUENCIA</th>
                    <th className="py-3 pl-4 text-xs font-semibold text-slate-500 dark:text-slate-400 uppercase tracking-wide">DISPOSITIVO</th>
                  </tr>
                </thead>
                <tbody>
                  {paginatedList.map((reg, index) => (
                    <tr key={reg.id_registro || index} className="border-b border-slate-100 dark:border-[#313D4A] last:border-0 hover:bg-slate-50 dark:hover:bg-[#313D4A] transition-colors">
                      <td className="py-3 pr-4 text-sm font-semibold text-slate-700 dark:text-slate-300">
                        {formatTime(reg.fecha_hora || reg.creado_en)}
                      </td>
                      <td className="py-3 px-4 text-sm text-center">
                        <span className="inline-flex items-center justify-center rounded-full bg-purple-50 dark:bg-purple-900/30 px-3.5 py-1 text-sm font-black text-purple-700 dark:text-purple-300 border border-purple-200 dark:border-purple-800">
                          {reg.cantidad_personas} bañistas
                        </span>
                      </td>
                      <td className="py-3 px-4 text-sm text-center">
                        {badgeAfluencia(reg.cantidad_personas)}
                      </td>
                      <td className="py-3 pl-4 text-sm font-medium text-slate-600 dark:text-slate-400">
                        <span className="inline-flex items-center gap-1.5 font-mono text-xs bg-slate-100 dark:bg-slate-800 px-2 py-0.5 rounded-lg border border-slate-200 dark:border-slate-700">
                          📷 {reg.id_dispositivo || 'ESP32-CAM'}
                        </span>
                      </td>
                    </tr>
                  ))}
                  {paginatedList.length === 0 && (
                    <tr>
                      <td colSpan="4" className="py-8 text-center text-sm text-slate-500 dark:text-slate-400">
                        No hay lecturas registradas por la cámara inteligente en la jornada de hoy.
                      </td>
                    </tr>
                  )}
                </tbody>
              </table>
            )}
          </div>
        </div>
      </div>

      {/* MODAL DETALLADO DE HISTORIAL DE AFORO DEL DÍA */}
      {modalAforo && (
        <div 
          className="fixed inset-0 z-50 flex items-center justify-center bg-black/60 backdrop-blur-sm p-4 overflow-y-auto"
          onClick={() => setModalAforo(null)}
        >
          <div 
            className="relative w-full max-w-4xl rounded-3xl bg-white dark:bg-[#24303F] border border-slate-200 dark:border-[#313D4A] shadow-2xl overflow-hidden my-6 animate-in fade-in zoom-in-95 duration-200"
            onClick={(e) => e.stopPropagation()}
          >
            {/* Header del Modal */}
            <div className="flex items-center justify-between border-b border-slate-100 dark:border-[#313D4A] px-7 py-5">
              <div className="flex items-center gap-3">
                <div className={`flex h-11 w-11 items-center justify-center rounded-xl ${
                  modalAforo === 'manual' 
                    ? 'bg-indigo-50 dark:bg-indigo-900/20 text-indigo-600 dark:text-indigo-400' 
                    : 'bg-purple-50 dark:bg-purple-900/20 text-purple-600 dark:text-purple-400'
                }`}>
                  {modalAforo === 'manual' ? (
                    <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
                      <path d="M17 21V19C17 17.9391 16.5786 16.9217 15.8284 16.1716C15.0783 15.4214 14.0609 15 13 15H5C3.93913 15 2.92172 15.4214 2.17157 16.1716C1.42143 16.9217 1 17.9391 1 19V21"/>
                      <path d="M9 11C11.2091 11 13 9.20914 13 7C13 4.79086 11.2091 3 9 3C6.79086 3 5 4.79086 5 7C5 9.20914 6.79086 11 9 11Z"/>
                    </svg>
                  ) : (
                    <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
                      <path d="M15 10L21 6V18L15 14M4 18H13C14.1046 18 15 17.1046 15 16V8C15 6.89543 14.1046 6 13 6H4C2.89543 6 2 6.89543 2 8V16C2 17.1046 2.89543 18 4 18Z"/>
                    </svg>
                  )}
                </div>
                <div>
                  <h3 className="text-xl font-bold text-slate-800 dark:text-white">
                    Registros del Día — {modalAforo === 'manual' ? 'Aforo Manual (Taquilla)' : 'Aforo Cámara Inteligente'}
                  </h3>
                  <p className="text-xs font-medium text-slate-500 dark:text-slate-400">
                    Historial cronológico completo de las lecturas registradas durante la jornada de hoy
                  </p>
                </div>
              </div>

              <button
                onClick={() => setModalAforo(null)}
                className="rounded-xl p-2 text-slate-400 hover:bg-slate-100 dark:hover:bg-slate-800 hover:text-slate-600 dark:hover:text-slate-200 transition-colors"
                title="Cerrar ventana"
              >
                <svg className="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M6 18L18 6M6 6l12 12" />
                </svg>
              </button>
            </div>

            {/* Selector de Pestaña dentro del Modal */}
            <div className="flex border-b border-slate-100 dark:border-[#313D4A] px-7 pt-3 bg-slate-50/50 dark:bg-slate-900/20 gap-3">
              <button
                onClick={() => { setModalAforo('manual'); setModalPage(1); }}
                className={`flex items-center gap-2 border-b-2 px-4 py-3 text-sm font-bold transition-all ${
                  modalAforo === 'manual'
                    ? 'border-indigo-600 text-indigo-600 dark:text-indigo-400'
                    : 'border-transparent text-slate-500 hover:text-slate-800 dark:hover:text-slate-200'
                }`}
              >
                <span>👥 Aforo Manual (Taquilla)</span>
                <span className="rounded-full bg-indigo-50 dark:bg-indigo-900/30 px-2 py-0.5 text-xs text-indigo-600 dark:text-indigo-400 font-semibold">
                  {sortedManualReadings.length}
                </span>
              </button>

              <button
                onClick={() => { setModalAforo('camara'); setModalPage(1); }}
                className={`flex items-center gap-2 border-b-2 px-4 py-3 text-sm font-bold transition-all ${
                  modalAforo === 'camara'
                    ? 'border-purple-600 text-purple-600 dark:text-purple-400'
                    : 'border-transparent text-slate-500 hover:text-slate-800 dark:hover:text-slate-200'
                }`}
              >
                <span>📷 Aforo Cámara IA</span>
                <span className="rounded-full bg-purple-50 dark:bg-purple-900/30 px-2 py-0.5 text-xs text-purple-600 dark:text-purple-400 font-semibold">
                  {sortedCameraReadings.length}
                </span>
              </button>
            </div>

            {/* Contenido del Modal */}
            <div className="p-7 max-h-[70vh] overflow-y-auto">
              {/* Tarjetas de métricas del día en el Modal */}
              {modalAforo === 'manual' ? (
                <div className="grid grid-cols-2 md:grid-cols-4 gap-4 mb-6">
                  <div className="rounded-xl border border-slate-200 dark:border-[#313D4A] bg-slate-50 dark:bg-slate-800/50 p-4">
                    <p className="text-xs font-semibold uppercase tracking-wider text-slate-400">Total Personas Hoy</p>
                    <p className="text-2xl font-black text-slate-800 dark:text-white mt-1">
                      {manualSummary.total_personas ?? sensorData?.aforo_manual ?? 0}
                    </p>
                  </div>
                  <div className="rounded-xl border border-slate-200 dark:border-[#313D4A] bg-slate-50 dark:bg-slate-800/50 p-4">
                    <p className="text-xs font-semibold uppercase tracking-wider text-emerald-500">Recaudado Hoy</p>
                    <p className="text-2xl font-black text-emerald-600 dark:text-emerald-400 mt-1">
                      Bs. {Number(manualSummary.total_recaudado ?? 0).toFixed(2)}
                    </p>
                  </div>
                  <div className="rounded-xl border border-slate-200 dark:border-[#313D4A] bg-slate-50 dark:bg-slate-800/50 p-4">
                    <p className="text-xs font-semibold uppercase tracking-wider text-blue-500">Tarifa 15 Bs</p>
                    <p className="text-2xl font-black text-blue-600 dark:text-blue-400 mt-1">
                      {manualSummary.total_tarifa_15 ?? 0} <span className="text-xs font-normal text-slate-400">pers.</span>
                    </p>
                  </div>
                  <div className="rounded-xl border border-slate-200 dark:border-[#313D4A] bg-slate-50 dark:bg-slate-800/50 p-4">
                    <p className="text-xs font-semibold uppercase tracking-wider text-indigo-500">Tarifa 20 Bs</p>
                    <p className="text-2xl font-black text-indigo-600 dark:text-indigo-400 mt-1">
                      {manualSummary.total_tarifa_20 ?? 0} <span className="text-xs font-normal text-slate-400">pers.</span>
                    </p>
                  </div>
                </div>
              ) : (
                <div className="grid grid-cols-2 md:grid-cols-4 gap-4 mb-6">
                  <div className="rounded-xl border border-slate-200 dark:border-[#313D4A] bg-slate-50 dark:bg-slate-800/50 p-4">
                    <p className="text-xs font-semibold uppercase tracking-wider text-slate-400">Último Conteo en Vivo</p>
                    <p className="text-2xl font-black text-slate-800 dark:text-white mt-1">
                      {cameraSummary.ultimo_conteo ?? sensorData?.aforo_camara ?? 0} <span className="text-xs font-normal text-slate-400">pers.</span>
                    </p>
                  </div>
                  <div className="rounded-xl border border-slate-200 dark:border-[#313D4A] bg-slate-50 dark:bg-slate-800/50 p-4">
                    <p className="text-xs font-semibold uppercase tracking-wider text-red-500">Pico Máximo del Día</p>
                    <p className="text-2xl font-black text-red-600 dark:text-red-400 mt-1">
                      {cameraSummary.pico_personas ?? 0} <span className="text-xs font-normal text-slate-400">bañistas</span>
                    </p>
                  </div>
                  <div className="rounded-xl border border-slate-200 dark:border-[#313D4A] bg-slate-50 dark:bg-slate-800/50 p-4">
                    <p className="text-xs font-semibold uppercase tracking-wider text-purple-500">Promedio del Día</p>
                    <p className="text-2xl font-black text-purple-600 dark:text-purple-400 mt-1">
                      {cameraSummary.promedio_personas ?? 0} <span className="text-xs font-normal text-slate-400">bañistas</span>
                    </p>
                  </div>
                  <div className="rounded-xl border border-slate-200 dark:border-[#313D4A] bg-slate-50 dark:bg-slate-800/50 p-4">
                    <p className="text-xs font-semibold uppercase tracking-wider text-blue-500">Total de Capturas</p>
                    <p className="text-2xl font-black text-blue-600 dark:text-blue-400 mt-1">
                      {sortedCameraReadings.length} <span className="text-xs font-normal text-slate-400">registros</span>
                    </p>
                  </div>
                </div>
              )}

              {/* Tabla dentro del Modal */}
              <div className="overflow-x-auto rounded-2xl border border-slate-200 dark:border-[#313D4A]">
                {modalAforo === 'manual' ? (
                  <table className="w-full table-auto">
                    <thead>
                      <tr className="border-b border-slate-200 dark:border-[#313D4A] bg-slate-50/70 dark:bg-slate-800/50 text-left">
                        <th className="py-3 px-4 text-xs font-semibold text-slate-500 dark:text-slate-400 uppercase tracking-wide">HORA</th>
                        <th className="py-3 px-4 text-xs font-semibold text-slate-500 dark:text-slate-400 uppercase tracking-wide text-center">TOTAL PERSONAS</th>
                        <th className="py-3 px-4 text-xs font-semibold text-slate-500 dark:text-slate-400 uppercase tracking-wide text-center">TARIFA 15 BS</th>
                        <th className="py-3 px-4 text-xs font-semibold text-slate-500 dark:text-slate-400 uppercase tracking-wide text-center">TARIFA 20 BS</th>
                        <th className="py-3 px-4 text-xs font-semibold text-slate-500 dark:text-slate-400 uppercase tracking-wide text-right">RECAUDADO</th>
                        <th className="py-3 px-4 text-xs font-semibold text-slate-500 dark:text-slate-400 uppercase tracking-wide">OBSERVACIONES</th>
                      </tr>
                    </thead>
                    <tbody>
                      {paginatedModalList.map((reg, index) => (
                        <tr key={reg.id_registro || index} className="border-b border-slate-100 dark:border-[#313D4A] last:border-0 hover:bg-slate-50 dark:hover:bg-[#313D4A] transition-colors">
                          <td className="py-3 px-4 text-sm font-semibold text-slate-700 dark:text-slate-300">
                            {formatTime(reg.hora_entrada || reg.creado_en)}
                          </td>
                          <td className="py-3 px-4 text-sm text-center">
                            <span className="inline-flex items-center justify-center rounded-full bg-indigo-50 dark:bg-indigo-900/30 px-3 py-0.5 text-xs font-bold text-indigo-700 dark:text-indigo-300 border border-indigo-200 dark:border-indigo-800">
                              {reg.total_personas} pers.
                            </span>
                          </td>
                          <td className="py-3 px-4 text-sm font-medium text-slate-700 dark:text-slate-300 text-center">
                            {reg.cantidad_tarifa_15 ?? 0}
                          </td>
                          <td className="py-3 px-4 text-sm font-medium text-slate-700 dark:text-slate-300 text-center">
                            {reg.cantidad_tarifa_20 ?? 0}
                          </td>
                          <td className="py-3 px-4 text-sm font-bold text-emerald-600 dark:text-emerald-400 text-right">
                            Bs. {Number(reg.total_recaudado ?? 0).toFixed(2)}
                          </td>
                          <td className="py-3 px-4 text-sm text-slate-500 dark:text-slate-400 italic">
                            {reg.observaciones || '—'}
                          </td>
                        </tr>
                      ))}
                      {paginatedModalList.length === 0 && (
                        <tr>
                          <td colSpan="6" className="py-8 text-center text-sm text-slate-500 dark:text-slate-400">
                            No se han registrado entradas de taquilla en la jornada de hoy.
                          </td>
                        </tr>
                      )}
                    </tbody>
                  </table>
                ) : (
                  <table className="w-full table-auto">
                    <thead>
                      <tr className="border-b border-slate-200 dark:border-[#313D4A] bg-slate-50/70 dark:bg-slate-800/50 text-left">
                        <th className="py-3 px-4 text-xs font-semibold text-slate-500 dark:text-slate-400 uppercase tracking-wide">HORA DE CAPTURA</th>
                        <th className="py-3 px-4 text-xs font-semibold text-slate-500 dark:text-slate-400 uppercase tracking-wide text-center">PERSONAS DETECTADAS</th>
                        <th className="py-3 px-4 text-xs font-semibold text-slate-500 dark:text-slate-400 uppercase tracking-wide text-center">NIVEL DE AFLUENCIA</th>
                        <th className="py-3 px-4 text-xs font-semibold text-slate-500 dark:text-slate-400 uppercase tracking-wide">DISPOSITIVO</th>
                      </tr>
                    </thead>
                    <tbody>
                      {paginatedModalList.map((reg, index) => (
                        <tr key={reg.id_registro || index} className="border-b border-slate-100 dark:border-[#313D4A] last:border-0 hover:bg-slate-50 dark:hover:bg-[#313D4A] transition-colors">
                          <td className="py-3 px-4 text-sm font-semibold text-slate-700 dark:text-slate-300">
                            {formatTime(reg.fecha_hora || reg.creado_en)}
                          </td>
                          <td className="py-3 px-4 text-sm text-center">
                            <span className="inline-flex items-center justify-center rounded-full bg-purple-50 dark:bg-purple-900/30 px-3.5 py-1 text-sm font-black text-purple-700 dark:text-purple-300 border border-purple-200 dark:border-purple-800">
                              {reg.cantidad_personas} bañistas
                            </span>
                          </td>
                          <td className="py-3 px-4 text-sm text-center">
                            {badgeAfluencia(reg.cantidad_personas)}
                          </td>
                          <td className="py-3 px-4 text-sm font-medium text-slate-600 dark:text-slate-400">
                            <span className="inline-flex items-center gap-1.5 font-mono text-xs bg-slate-100 dark:bg-slate-800 px-2.5 py-1 rounded-lg border border-slate-200 dark:border-slate-700">
                              📷 {reg.id_dispositivo || 'ESP32-CAM'}
                            </span>
                          </td>
                        </tr>
                      ))}
                      {paginatedModalList.length === 0 && (
                        <tr>
                          <td colSpan="4" className="py-8 text-center text-sm text-slate-500 dark:text-slate-400">
                            No hay lecturas registradas por la cámara inteligente en la jornada de hoy.
                          </td>
                        </tr>
                      )}
                    </tbody>
                  </table>
                )}
              </div>

              {/* Paginación del Modal */}
              {modalList.length > 0 && (
                <div className="mt-5 flex items-center justify-between">
                  <p className="text-xs font-medium text-slate-500 dark:text-slate-400">
                    Mostrando {(modalPage - 1) * itemsPerPage + 1} - {Math.min(modalPage * itemsPerPage, modalList.length)} de {modalList.length} registros
                  </p>

                  <div className="flex items-center gap-2">
                    <button
                      onClick={() => setModalPage((prev) => Math.max(prev - 1, 1))}
                      disabled={modalPage === 1}
                      className="flex h-8 w-8 items-center justify-center rounded-lg border border-slate-200 dark:border-slate-700 bg-white dark:bg-slate-800 text-slate-600 dark:text-slate-300 transition-all hover:bg-slate-100 dark:hover:bg-slate-700 disabled:opacity-40 disabled:cursor-not-allowed text-xs font-bold"
                    >
                      ←
                    </button>
                    <span className="text-xs font-semibold text-slate-700 dark:text-slate-300">
                      Página {modalPage} de {modalTotalPages}
                    </span>
                    <button
                      onClick={() => setModalPage((prev) => Math.min(prev + 1, modalTotalPages))}
                      disabled={modalPage === modalTotalPages}
                      className="flex h-8 w-8 items-center justify-center rounded-lg border border-slate-200 dark:border-slate-700 bg-white dark:bg-slate-800 text-slate-600 dark:text-slate-300 transition-all hover:bg-slate-100 dark:hover:bg-slate-700 disabled:opacity-40 disabled:cursor-not-allowed text-xs font-bold"
                    >
                      →
                    </button>
                  </div>
                </div>
              )}
            </div>

            {/* Footer del Modal */}
            <div className="flex items-center justify-end border-t border-slate-100 dark:border-[#313D4A] px-7 py-4 bg-slate-50/50 dark:bg-slate-900/20">
              <button
                onClick={() => setModalAforo(null)}
                className="rounded-xl bg-slate-800 dark:bg-slate-700 hover:bg-slate-900 dark:hover:bg-slate-600 text-white font-bold text-sm px-5 py-2.5 transition-all shadow-sm"
              >
                Cerrar
              </button>
            </div>
          </div>
        </div>
      )}

      {/* MODAL DE GENERACIÓN Y EXPORTACIÓN DE REPORTES INSTITUCIONALES */}
      <ReportesModal
        isOpen={showReportModal}
        onClose={() => setShowReportModal(false)}
      />
    </>
  )
}

function badgeAfluencia(cantidad) {
  if (cantidad > 30) {
    return (
      <span className="inline-flex items-center gap-1.5 rounded-full bg-red-50 dark:bg-red-900/20 px-2.5 py-0.5 text-xs font-semibold text-red-600 dark:text-red-400 border border-red-200 dark:border-red-800">
        <span className="h-1.5 w-1.5 rounded-full bg-red-500"></span>
        Alta afluencia
      </span>
    )
  }
  if (cantidad > 15) {
    return (
      <span className="inline-flex items-center gap-1.5 rounded-full bg-amber-50 dark:bg-amber-900/20 px-2.5 py-0.5 text-xs font-semibold text-amber-600 dark:text-amber-400 border border-amber-200 dark:border-amber-800">
        <span className="h-1.5 w-1.5 rounded-full bg-amber-500"></span>
        Moderada
      </span>
    )
  }
  return (
    <span className="inline-flex items-center gap-1.5 rounded-full bg-emerald-50 dark:bg-emerald-900/20 px-2.5 py-0.5 text-xs font-semibold text-emerald-600 dark:text-emerald-400 border border-emerald-200 dark:border-emerald-800">
      <span className="h-1.5 w-1.5 rounded-full bg-emerald-500"></span>
      Baja / Normal
    </span>
  )
}

function formatValue(value) { return value === null || value === undefined ? '—' : Number(value).toFixed(2) }

function formatTime(value) {
  if (!value) return '—'
  // Extrae directamente la hora de la cadena (ej: '2026-09-13T20:30:15...' -> '20:30:15')
  if (typeof value === 'string' && value.includes('T')) {
    const timePart = value.split('T')[1]
    if (timePart) {
      return timePart.substring(0, 8)
    }
  }
  const dateObj = new Date(value)
  return dateObj.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit', second: '2-digit', hour12: false })
}

function phState(value) { if (value === undefined || value === null) return 'empty'; return value < 7 || value > 7.6 ? 'warning' : 'normal' }
function turbidityState(value) { if (value === undefined || value === null) return 'empty'; return value > 10 ? 'danger' : value > 5 ? 'warning' : 'normal' }
