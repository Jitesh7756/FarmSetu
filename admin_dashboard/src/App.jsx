
import { useEffect, useMemo, useState } from 'react'
import {
  LayoutDashboard, Users, ShoppingBag, ClipboardList, Sprout,
  Bug, FlaskConical, ShieldCheck, Store, IndianRupee, BrainCircuit,
  LogOut, Menu, X, Plus, Search, RefreshCw, Pencil, Trash2,
  Leaf, TrendingUp, Package, AlertCircle, CheckCircle2, Eye,
} from 'lucide-react'
import {
  ResponsiveContainer, BarChart, Bar, XAxis, YAxis,
  Tooltip, CartesianGrid,
} from 'recharts'
import './App.css'

const API = 'http://127.0.0.1:8000'

const sections = [
  { id: 'dashboard', label: 'Dashboard', icon: LayoutDashboard },
  { id: 'farmers', label: 'Farmers', icon: Users },
  { id: 'products', label: 'Marketplace Products', icon: ShoppingBag },
  { id: 'orders', label: 'Orders', icon: ClipboardList },
  { id: 'crops', label: 'Crop Management', icon: Sprout },
  { id: 'diseases', label: 'Disease Management', icon: Bug },
  { id: 'fertilizers', label: 'Fertilizers', icon: FlaskConical },
  { id: 'pesticides', label: 'Pesticides', icon: ShieldCheck },
  { id: 'vendors', label: 'Vendors', icon: Store },
  { id: 'prices', label: 'Price Records', icon: IndianRupee },
  { id: 'analytics', label: 'AI Analytics', icon: BrainCircuit },
]

const emptyForm = {
  name: '', description: '', details: '', price: '', location: '', is_active: true,
}

function App() {
  const [token, setToken] = useState(() => localStorage.getItem('farmsetu_admin_token') || '')
  const [username, setUsername] = useState(() => localStorage.getItem('farmsetu_admin_username') || '')
  const [active, setActive] = useState('dashboard')
  const [mobileMenu, setMobileMenu] = useState(false)
  const [loading, setLoading] = useState(false)
  const [error, setError] = useState('')
  const [notice, setNotice] = useState('')
  const [dashboard, setDashboard] = useState(null)
  const [rows, setRows] = useState([])
  const [search, setSearch] = useState('')
  const [formOpen, setFormOpen] = useState(false)
  const [editing, setEditing] = useState(null)
  const [form, setForm] = useState(emptyForm)
  const [login, setLogin] = useState({ username: '', password: '' })

  const isContentSection = sections.some((s) => s.id === active && ![
    'dashboard', 'farmers', 'products', 'orders', 'analytics',
  ].includes(s.id))

  const currentSection = sections.find((s) => s.id === active)

  async function request(path, options = {}) {
    const response = await fetch(`${API}${path}`, {
      ...options,
      headers: {
        'Content-Type': 'application/json',
        ...(token ? { Authorization: `Bearer ${token}` } : {}),
        ...options.headers,
      },
    })

    const data = await response.json().catch(() => ({}))

    if (!response.ok) {
      if (response.status === 401 && token) {
        logout()
      }
      throw new Error(data.detail || `Request failed (${response.status})`)
    }
    return data
  }

  async function handleLogin(event) {
    event.preventDefault()
    setLoading(true)
    setError('')
    try {
      const response = await fetch(`${API}/admin/auth/login`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(login),
      })
      const data = await response.json().catch(() => ({}))
      if (!response.ok) throw new Error(data.detail || 'Login failed.')

      localStorage.setItem('farmsetu_admin_token', data.access_token)
      localStorage.setItem('farmsetu_admin_username', data.username || login.username)
      setToken(data.access_token)
      setUsername(data.username || login.username)
      setNotice('Welcome to FarmSetu Admin.')
    } catch (err) {
      setError(err.message || 'Unable to connect to the backend.')
    } finally {
      setLoading(false)
    }
  }

  function logout() {
    localStorage.removeItem('farmsetu_admin_token')
    localStorage.removeItem('farmsetu_admin_username')
    setToken('')
    setUsername('')
    setRows([])
    setDashboard(null)
    setActive('dashboard')
  }

  async function loadDashboard() {
    setLoading(true)
    setError('')
    try {
      const data = await request('/admin/dashboard')
      setDashboard(data)
    } catch (err) {
      setError(err.message)
    } finally {
      setLoading(false)
    }
  }

  async function loadRows(section = active) {
    setLoading(true)
    setError('')
    try {
      let path = ''
      if (section === 'farmers') path = '/admin/farmers'
      else if (section === 'products') path = '/admin/products'
      else if (section === 'orders') path = '/admin/orders'
      else if (section === 'analytics') path = '/admin/ai-analytics'
      else path = `/admin/content/${section}`

      const data = await request(path)
      setRows(Array.isArray(data) ? data : [])
    } catch (err) {
      setRows([])
      setError(err.message)
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => {
    if (!token) return
    if (active === 'dashboard') loadDashboard()
    else loadRows(active)
    // Data is reloaded when the selected section changes.
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [token, active])

  function openCreate() {
    setEditing(null)
    setForm(emptyForm)
    setFormOpen(true)
    setError('')
  }

  function openEdit(record) {
    setEditing(record.id)
    setForm({
      name: record.name || '',
      description: record.description || '',
      details: record.details || '',
      price: record.price ?? '',
      location: record.location || '',
      is_active: record.is_active ?? true,
    })
    setFormOpen(true)
    setError('')
  }

  async function saveContent(event) {
    event.preventDefault()
    setLoading(true)
    setError('')
    setNotice('')
    try {
      const payload = {
        ...form,
        price: form.price === '' ? null : Number(form.price),
      }
      const path = `/admin/content/${active}${editing ? `/${editing}` : ''}`
      await request(path, {
        method: editing ? 'PUT' : 'POST',
        body: JSON.stringify(payload),
      })
      setFormOpen(false)
      setNotice(editing ? 'Record updated successfully.' : 'Record added successfully.')
      await loadRows(active)
    } catch (err) {
      setError(err.message)
    } finally {
      setLoading(false)
    }
  }

  async function deleteContent(record) {
    if (!window.confirm(`Delete "${record.name}"? This action cannot be undone.`)) return
    setLoading(true)
    setError('')
    setNotice('')
    try {
      await request(`/admin/content/${active}/${record.id}`, { method: 'DELETE' })
      setNotice('Record deleted successfully.')
      await loadRows(active)
    } catch (err) {
      setError(err.message)
    } finally {
      setLoading(false)
    }
  }

  const filteredRows = useMemo(() => {
    const term = search.toLowerCase().trim()
    if (!term) return rows
    return rows.filter((row) => JSON.stringify(row).toLowerCase().includes(term))
  }, [rows, search])

  if (!token) {
    return (
      <div className="login-page">
        <div className="login-decoration decoration-one" />
        <div className="login-decoration decoration-two" />
        <form className="login-card" onSubmit={handleLogin}>
          <div className="brand-mark"><Leaf size={30} /></div>
          <div className="login-brand">FarmSetu</div>
          <p className="login-tagline">AI-powered Smart Farming Platform</p>
          <div className="login-divider" />
          <h1>Administrator Login</h1>
          <p className="muted">Sign in to manage your FarmSetu platform.</p>
          {error && <div className="alert error"><AlertCircle size={17} />{error}</div>}
          <label>Username</label>
          <input
            required
            autoComplete="username"
            value={login.username}
            onChange={(e) => setLogin({ ...login, username: e.target.value })}
            placeholder="Enter admin username"
          />
          <label>Password</label>
          <input
            required
            type="password"
            autoComplete="current-password"
            value={login.password}
            onChange={(e) => setLogin({ ...login, password: e.target.value })}
            placeholder="Enter admin password"
          />
          <button className="primary-button login-button" disabled={loading}>
            {loading ? 'Signing in...' : 'Sign in to Dashboard'}
          </button>
          <p className="login-footnote">Authorized administrators only</p>
        </form>
      </div>
    )
  }

  const chartData = dashboard ? [
    { name: 'Farmers', total: dashboard.farmers || 0 },
    { name: 'Products', total: dashboard.products || 0 },
    { name: 'Orders', total: dashboard.orders || 0 },
    { name: 'Content', total: dashboard.content_records || 0 },
  ] : []

  function statCard(label, value, icon, color) {
    const Icon = icon
    return (
      <div className="stat-card" key={label}>
        <div className={`stat-icon ${color}`}><Icon size={22} /></div>
        <div>
          <p>{label}</p>
          <h2>{value ?? 0}</h2>
        </div>
      </div>
    )
  }

  function renderDashboard() {
    if (!dashboard) {
      return <div className="empty-state">Dashboard statistics will appear here.</div>
    }
    return (
      <>
        <div className="stats-grid">
          {statCard('Registered Farmers', dashboard.farmers, Users, 'green')}
          {statCard('Marketplace Products', dashboard.products, Package, 'blue')}
          {statCard('Active Products', dashboard.active_products, CheckCircle2, 'orange')}
          {statCard('Total Orders', dashboard.orders, ClipboardList, 'purple')}
        </div>
        <div className="stats-grid secondary-stats">
          {statCard('Recorded Revenue', `₹${Number(dashboard.revenue || 0).toLocaleString('en-IN')}`, TrendingUp, 'green')}
          {statCard('Managed Content Records', dashboard.content_records, Sprout, 'blue')}
        </div>
        <div className="panel chart-panel">
          <div className="panel-heading">
            <div>
              <h3>Platform Overview</h3>
              <p className="muted">Current records available in your FarmSetu database</p>
            </div>
            <button className="icon-button" onClick={loadDashboard} title="Refresh"><RefreshCw size={18} /></button>
          </div>
          <div className="chart-area">
            <ResponsiveContainer width="100%" height="100%">
              <BarChart data={chartData}>
                <CartesianGrid strokeDasharray="3 3" vertical={false} />
                <XAxis dataKey="name" />
                <YAxis allowDecimals={false} />
                <Tooltip />
                <Bar dataKey="total" fill="#26834a" radius={[6, 6, 0, 0]} />
              </BarChart>
            </ResponsiveContainer>
          </div>
        </div>
        <div className="panel info-panel">
          <Leaf size={24} />
          <div>
            <h3>Welcome to FarmSetu Admin</h3>
            <p>Manage farmer records, marketplace activity and farming knowledge from one place.</p>
          </div>
        </div>
      </>
    )
  }

  function renderAnalytics() {
    const analytics = rows
    return (
      <div className="panel analytics-panel">
        <div className="analytics-icon"><BrainCircuit size={30} /></div>
        <h2>AI Model Evaluation</h2>
        <p className="muted">{analytics.notice || 'AI model evaluation information from the backend.'}</p>
        <div className="metric-grid">
          {[
            ['Accuracy', analytics.model_metrics?.accuracy],
            ['Precision', analytics.model_metrics?.precision],
            ['Recall', analytics.model_metrics?.recall],
            ['F1 Score', analytics.model_metrics?.f1_score],
          ].map(([label, value]) => (
            <div className="metric-card" key={label}>
              <span>{label}</span>
              <strong>{value == null ? 'Not available' : `${(value * 100).toFixed(2)}%`}</strong>
            </div>
          ))}
        </div>
        <div className="alert info"><AlertCircle size={18} />Metrics must be calculated using a labelled test dataset. The dashboard does not invent model performance values.</div>
        <p className="model-status">Model status: <strong>{analytics.model_status || 'Not reported'}</strong></p>
      </div>
    )
  }

  function renderTable() {
    if (active === 'analytics') return renderAnalytics()

    const columns = {
      farmers: [
        ['ID', 'id'], ['Full Name', 'full_name'], ['Mobile', 'mobile'],
        ['Email', 'email'], ['Village', 'village'], ['District', 'district'],
      ],
      products: [
        ['ID', 'id'], ['Product', 'title'], ['Category', 'category'],
        ['Price', 'price'], ['Unit', 'unit'], ['Quantity', 'quantity'],
        ['Location', 'location'], ['Active', 'is_active'],
      ],
      orders: [
        ['ID', 'id'], ['Product', 'product_title'], ['Buyer ID', 'buyer_id'],
        ['Seller ID', 'seller_id'], ['Quantity', 'quantity'],
        ['Total Price', 'total_price'], ['Status', 'status'], ['Created', 'created_at'],
      ],
    }

    const contentColumns = [
      ['ID', 'id'], ['Name', 'name'], ['Description', 'description'],
      ['Details', 'details'], ['Price', 'price'], ['Location', 'location'], ['Status', 'is_active'],
    ]
    const activeColumns = columns[active] || contentColumns
    const canManage = isContentSection

    return (
      <div className="panel table-panel">
        <div className="table-toolbar">
          <div className="search-box">
            <Search size={17} />
            <input value={search} onChange={(e) => setSearch(e.target.value)} placeholder="Search records..." />
          </div>
          <div className="toolbar-actions">
            <button className="secondary-button" onClick={() => loadRows(active)}><RefreshCw size={16} /> Refresh</button>
            {canManage && <button className="primary-button" onClick={openCreate}><Plus size={17} /> Add Record</button>}
          </div>
        </div>
        {loading ? <div className="empty-state">Loading records...</div> : filteredRows.length === 0 ? (
          <div className="empty-state">
            <Package size={30} />
            <h3>No records found</h3>
            <p>There are no records to display in this section yet.</p>
          </div>
        ) : (
          <div className="table-scroll">
            <table>
              <thead><tr>
                {activeColumns.map(([label]) => <th key={label}>{label}</th>)}
                {canManage && <th>Actions</th>}
              </tr></thead>
              <tbody>
                {filteredRows.map((row, index) => (
                  <tr key={row.id ?? index}>
                    {activeColumns.map(([label, key]) => (
                      <td key={key}>
                        {key === 'is_active'
                          ? <span className={`status-pill ${row[key] ? 'active' : 'inactive'}`}>{row[key] ? 'Active' : 'Inactive'}</span>
                          : key === 'price' || key === 'total_price'
                            ? row[key] == null ? '—' : `₹${Number(row[key]).toLocaleString('en-IN')}`
                            : row[key] == null || row[key] === '' ? '—' : String(row[key])}
                      </td>
                    ))}
                    {canManage && <td>
                      <div className="row-actions">
                        <button className="icon-button edit" title="Edit" onClick={() => openEdit(row)}><Pencil size={16} /></button>
                        <button className="icon-button delete" title="Delete" onClick={() => deleteContent(row)}><Trash2 size={16} /></button>
                      </div>
                    </td>}
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
        <div className="table-footer">Showing {filteredRows.length} record(s)</div>
      </div>
    )
  }

  return (
    <div className="admin-layout">
      {mobileMenu && <button className="mobile-overlay" onClick={() => setMobileMenu(false)} aria-label="Close menu" />}
      <aside className={`sidebar ${mobileMenu ? 'sidebar-open' : ''}`}>
        <div className="sidebar-brand">
          <div className="brand-mark small"><Leaf size={23} /></div>
          <div><strong>FarmSetu</strong><span>ADMIN PANEL</span></div>
          <button className="mobile-close" onClick={() => setMobileMenu(false)}><X size={20} /></button>
        </div>
        <div className="sidebar-label">MAIN MENU</div>
        <nav>
          {sections.map((section) => {
            const Icon = section.icon
            return (
              <button
                key={section.id}
                className={`nav-item ${active === section.id ? 'selected' : ''}`}
                onClick={() => {
                  setActive(section.id)
                  setSearch('')
                  setFormOpen(false)
                  setMobileMenu(false)
                  setError('')
                  setNotice('')
                }}
              >
                <Icon size={18} /><span>{section.label}</span>
              </button>
            )
          })}
        </nav>
        <div className="sidebar-bottom">
          <div className="admin-profile">
            <div className="avatar">{(username || 'A').charAt(0).toUpperCase()}</div>
            <div className="profile-text"><strong>{username || 'Administrator'}</strong><span>Administrator</span></div>
          </div>
          <button className="logout-button" onClick={logout}><LogOut size={17} /> Sign out</button>
        </div>
      </aside>

      <main className="main-area">
        <header className="topbar">
          <button className="mobile-menu-button" onClick={() => setMobileMenu(true)}><Menu size={22} /></button>
          <div><span className="topbar-eyebrow">FARMSETU MANAGEMENT</span><strong>Admin Dashboard</strong></div>
          <div className="topbar-right"><span className="online-dot" /> System connected</div>
        </header>

        <section className="content-area">
          <div className="page-heading">
            <div>
              <p className="breadcrumb">Admin / {currentSection?.label}</p>
              <h1>{currentSection?.label || 'Dashboard'}</h1>
              <p className="muted">
                {active === 'dashboard' ? 'Monitor your platform at a glance.' :
                  active === 'analytics' ? 'Review AI model evaluation information.' :
                    isContentSection ? `Manage ${currentSection?.label.toLowerCase()} records.` :
                      `View and monitor ${currentSection?.label.toLowerCase()}.`}
              </p>
            </div>
            {active === 'dashboard' && <button className="secondary-button" onClick={loadDashboard}><RefreshCw size={16} /> Refresh</button>}
          </div>

          {error && <div className="alert error"><AlertCircle size={17} />{error}</div>}
          {notice && <div className="alert success"><CheckCircle2 size={17} />{notice}<button onClick={() => setNotice('')}><X size={15} /></button></div>}

          {active === 'dashboard' ? renderDashboard() : renderTable()}
        </section>
        <footer className="footer">© {new Date().getFullYear()} FarmSetu · AI-powered Smart Farming Platform</footer>
      </main>

      {formOpen && (
        <div className="modal-backdrop" onClick={() => setFormOpen(false)}>
          <form className="record-modal" onSubmit={saveContent} onClick={(e) => e.stopPropagation()}>
            <div className="modal-heading">
              <div><h2>{editing ? 'Edit Record' : 'Add New Record'}</h2><p className="muted">{currentSection?.label}</p></div>
              <button type="button" className="icon-button" onClick={() => setFormOpen(false)}><X size={20} /></button>
            </div>
            <label>Name *</label>
            <input required minLength={2} maxLength={150} value={form.name} onChange={(e) => setForm({ ...form, name: e.target.value })} placeholder="Enter name" />
            <label>Description</label>
            <textarea maxLength={1500} rows={3} value={form.description} onChange={(e) => setForm({ ...form, description: e.target.value })} placeholder="Short description" />
            <label>Details</label>
            <textarea maxLength={1500} rows={3} value={form.details} onChange={(e) => setForm({ ...form, details: e.target.value })} placeholder="Additional information" />
            <div className="form-two-columns">
              <div><label>Price (₹)</label><input type="number" min="0" step="0.01" value={form.price} onChange={(e) => setForm({ ...form, price: e.target.value })} placeholder="Optional" /></div>
              <div><label>Location</label><input maxLength={150} value={form.location} onChange={(e) => setForm({ ...form, location: e.target.value })} placeholder="Optional" /></div>
            </div>
            <label className="checkbox-label"><input type="checkbox" checked={form.is_active} onChange={(e) => setForm({ ...form, is_active: e.target.checked })} /> Active record</label>
            <div className="modal-actions">
              <button type="button" className="secondary-button" onClick={() => setFormOpen(false)}>Cancel</button>
              <button className="primary-button" disabled={loading}>{loading ? 'Saving...' : editing ? 'Save Changes' : 'Create Record'}</button>
            </div>
          </form>
        </div>
      )}
    </div>
  )
}

export default App
