import React, { useState, useEffect } from 'react'
import './App.css'

const API_URL = import.meta.env.VITE_API_URL || 'http://localhost:8080'
const POLL_INTERVAL = 3000 // 轮询间隔：5秒

function App() {
  const [formData, setFormData] = useState({
    name: '',
    email: '',
    message: ''
  })
  const [activeUsers, setActiveUsers] = useState(0)
  const [totalSubmits, setTotalSubmits] = useState(0)
  const [submitStatus, setSubmitStatus] = useState('')
  const [isSubmitting, setIsSubmitting] = useState(false)

  // 定时轮询统计数据
  useEffect(() => {
    // 页面加载时立即获取一次
    fetchStats()

    // 设置定时轮询
    const interval = setInterval(() => {
      fetchStats()
    }, POLL_INTERVAL)

    // 组件卸载时清除定时器
    return () => {
      clearInterval(interval)
    }
  }, [])

  // 获取统计数据
  const fetchStats = async () => {
    try {
      const response = await fetch(`${API_URL}/api/stats`)
      if (response.ok) {
        const data = await response.json()
        setActiveUsers(data.activeUsers)
        setTotalSubmits(data.totalSubmits)
      }
    } catch (error) {
      console.error('获取统计数据失败:', error)
    }
  }

  // 处理表单输入
  const handleChange = (e) => {
    const { name, value } = e.target
    setFormData(prev => ({
      ...prev,
      [name]: value
    }))
  }

  // 处理表单提交
  const handleSubmit = async (e) => {
    e.preventDefault()
    setIsSubmitting(true)
    setSubmitStatus('')

    try {
      console.log('提交表单到:', `${API_URL}/api/submit`)
      console.log('提交数据:', formData)
      
      const response = await fetch(`${API_URL}/api/submit`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
        },
        body: JSON.stringify(formData),
      })

      console.log('响应状态:', response.status, response.statusText)

      // 检查响应是否成功
      if (!response.ok) {
        const errorText = await response.text()
        console.error('服务器错误:', errorText)
        setSubmitStatus('error')
        setTimeout(() => setSubmitStatus(''), 3000)
        return
      }

      const data = await response.json()
      console.log('响应数据:', data)

      if (data.success) {
        setSubmitStatus('success')
        setFormData({ name: '', email: '', message: '' })
        // 更新统计数据
        fetchStats()
        // 3秒后清除状态
        setTimeout(() => setSubmitStatus(''), 3000)
      } else {
        setSubmitStatus('error')
        setTimeout(() => setSubmitStatus(''), 3000)
      }
    } catch (error) {
      console.error('提交失败:', error)
      console.error('错误详情:', error.message)
      setSubmitStatus('error')
      setTimeout(() => setSubmitStatus(''), 3000)
    } finally {
      setIsSubmitting(false)
    }
  }

  return (
    <div className="app">
      <div className="container">
        <header className="header">
          <h3>🐳 Docker Study</h3>
          <p className="subtitle">React + Golang + Docker</p>
        </header>

        <div className="stats-card">
          <div className="stat-item">
            <div className="stat-label">Real-time Active Users</div>
            <div className="stat-value">{activeUsers}</div>
          </div>
          <div className="stat-item">
            <div className="stat-label">Total Submits</div>
            <div className="stat-value">{totalSubmits}</div>
          </div>
        </div>

        <div className="form-card">
          <h2>Submit Form</h2>
          <form onSubmit={handleSubmit}>
            <div className="form-group">
              <label htmlFor="name">Name *</label>
              <input
                type="text"
                id="name"
                name="name"
                value={formData.name}
                onChange={handleChange}
                required
                placeholder="Enter your name"
              />
            </div>

            <div className="form-group">
              <label htmlFor="email">Email *</label>
              <input
                type="email"
                id="email"
                name="email"
                value={formData.email}
                onChange={handleChange}
                required
                placeholder="Enter your email"
              />
            </div>

            <div className="form-group">
              <label htmlFor="message">Message</label>
              <textarea
                id="message"
                name="message"
                value={formData.message}
                onChange={handleChange}
                rows="4"
                placeholder="Enter your message (optional)"
              />
            </div>

            <button
              type="submit"
              className="submit-btn"
              disabled={isSubmitting}
            >
              {isSubmitting ? 'Submitting...' : 'Submit'}
            </button>

            {submitStatus === 'success' && (
              <div className="status-message success">
                ✅ Form submitted successfully!
              </div>
            )}

            {submitStatus === 'error' && (
              <div className="status-message error">
                ❌ Submission failed, please try again later
              </div>
            )}
          </form>
        </div>
      </div>
    </div>
  )
}

export default App

