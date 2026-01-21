package main

import (
	"encoding/json"
	"log"
	"net/http"
	"os"
	"sync"
	"time"

	"github.com/gorilla/mux"
)

// 活跃用户管理器 - 基于时间窗口统计
type ActiveUserManager struct {
	visits    map[string]time.Time // IP地址 -> 最后访问时间
	visitsMux sync.RWMutex
	window    time.Duration // 活跃时间窗口（30秒）
}

var activeUserManager = &ActiveUserManager{
	visits: make(map[string]time.Time),
	window: 30 * time.Second,
}

// 表单提交数据结构
type FormData struct {
	Name    string `json:"name"`
	Email   string `json:"email"`
	Message string `json:"message"`
}

// 响应结构
type Response struct {
	Success bool   `json:"success"`
	Message string `json:"message"`
}

// 统计数据
type Stats struct {
	ActiveUsers int `json:"activeUsers"`
	TotalSubmits int `json:"totalSubmits"`
}

var (
	totalSubmits int
	submitsMux   sync.RWMutex
)

func main() {
	r := mux.NewRouter()

	// CORS 中间件
	r.Use(corsMiddleware)

	// API 路由
	api := r.PathPrefix("/api").Subrouter()
	api.HandleFunc("/submit", handleSubmit).Methods("POST", "OPTIONS")
	api.HandleFunc("/stats", handleStats).Methods("GET", "OPTIONS")

	// 健康检查
	r.HandleFunc("/health", func(w http.ResponseWriter, r *http.Request) {
		json.NewEncoder(w).Encode(map[string]string{"status": "ok"})
	}).Methods("GET")

	// 启动清理协程，定期清理过期的访问记录
	go activeUserManager.cleanup()

	port := os.Getenv("PORT")
	if port == "" {
		port = "8080"
	}

	log.Printf("服务器启动在端口 %s", port)
	log.Fatal(http.ListenAndServe(":"+port, r))
}

// CORS 中间件
func corsMiddleware(next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Access-Control-Allow-Origin", "*")
		w.Header().Set("Access-Control-Allow-Methods", "GET, POST, PUT, DELETE, OPTIONS")
		w.Header().Set("Access-Control-Allow-Headers", "Content-Type, Authorization")

		if r.Method == "OPTIONS" {
			w.WriteHeader(http.StatusOK)
			return
		}

		next.ServeHTTP(w, r)
	})
}

// 处理表单提交
func handleSubmit(w http.ResponseWriter, r *http.Request) {
	var formData FormData
	if err := json.NewDecoder(r.Body).Decode(&formData); err != nil {
		http.Error(w, "无效的请求数据", http.StatusBadRequest)
		return
	}

	// 简单的数据验证
	if formData.Name == "" || formData.Email == "" {
		http.Error(w, "姓名和邮箱不能为空", http.StatusBadRequest)
		return
	}

	// 增加提交计数
	submitsMux.Lock()
	totalSubmits++
	submitsMux.Unlock()

	log.Printf("收到表单提交: 姓名=%s, 邮箱=%s, 消息=%s", formData.Name, formData.Email, formData.Message)

	// 返回成功响应
	response := Response{
		Success: true,
		Message: "表单提交成功！",
	}

	w.Header().Set("Content-Type", "application/json")
	json.NewEncoder(w).Encode(response)
}

// 处理统计数据请求
func handleStats(w http.ResponseWriter, r *http.Request) {
	// 记录当前访问（用于统计活跃用户）
	clientIP := getClientIP(r)
	activeUserManager.recordVisit(clientIP)

	// 获取活跃用户数
	activeUsers := activeUserManager.getActiveUsers()

	submitsMux.RLock()
	total := totalSubmits
	submitsMux.RUnlock()

	stats := Stats{
		ActiveUsers:  activeUsers,
		TotalSubmits: total,
	}

	w.Header().Set("Content-Type", "application/json")
	w.Header().Set("Access-Control-Allow-Origin", "*")
	
	if err := json.NewEncoder(w).Encode(stats); err != nil {
		log.Printf("编码统计数据失败: %v", err)
		http.Error(w, "内部服务器错误", http.StatusInternalServerError)
	}
}

// 获取客户端 IP
func getClientIP(r *http.Request) string {
	// 优先从 X-Forwarded-For 获取（如果经过代理）
	forwarded := r.Header.Get("X-Forwarded-For")
	if forwarded != "" {
		return forwarded
	}
	// 从 X-Real-IP 获取
	realIP := r.Header.Get("X-Real-IP")
	if realIP != "" {
		return realIP
	}
	// 直接获取 RemoteAddr
	return r.RemoteAddr
}

// 记录访问
func (m *ActiveUserManager) recordVisit(ip string) {
	m.visitsMux.Lock()
	defer m.visitsMux.Unlock()
	m.visits[ip] = time.Now()
}

// 获取活跃用户数（在时间窗口内的访问）
func (m *ActiveUserManager) getActiveUsers() int {
	m.visitsMux.RLock()
	defer m.visitsMux.RUnlock()
	
	now := time.Now()
	count := 0
	for _, visitTime := range m.visits {
		if now.Sub(visitTime) <= m.window {
			count++
		}
	}
	return count
}

// 清理过期的访问记录
func (m *ActiveUserManager) cleanup() {
	ticker := time.NewTicker(1 * time.Minute)
	defer ticker.Stop()
	
	for range ticker.C {
		m.visitsMux.Lock()
		now := time.Now()
		for ip, visitTime := range m.visits {
			if now.Sub(visitTime) > m.window*2 {
				delete(m.visits, ip)
			}
		}
		m.visitsMux.Unlock()
	}
}


