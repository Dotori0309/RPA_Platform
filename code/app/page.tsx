"use client"

import type React from "react"
import Link from "next/link"
import { useState, useRef, useCallback, useEffect } from "react"
import { Button } from "@/components/ui/button"
import { ScrollArea } from "@/components/ui/scroll-area"
import { Card } from "@/components/ui/card"
import { Dialog, DialogContent, DialogHeader, DialogTitle, DialogDescription, DialogFooter } from "@/components/ui/dialog"
import { Input } from "@/components/ui/input"
import { Textarea } from "@/components/ui/textarea"
import { Label } from "@/components/ui/label"
import { Download, Chrome, Mouse, FileText, Mail, RotateCcw, HelpCircle, Upload, Users } from "lucide-react"

import { NaturalLanguageInput } from "../components/natural-language-input"
import { BlockConnection } from "../components/block-connection"
import { EnhancedBlock } from "../components/enhanced-block"
import { AIBlockGenerator } from "../utils/ai-block-generator"

import type { BlockType, PlacedBlock, Connection } from "../types/block-types"

/* ------------------------------------------------------------------------ */
/*  1.  블록 라이브러리 정의                                                */
/* ------------------------------------------------------------------------ */

const blockLibrary: BlockType[] = [
  {
    id: "browser-start",
    name: "크롬 브라우저 열기",
    category: "브라우저 제어",
    color: "bg-blue-500",
    icon: <Chrome className="w-4 h-4" />,
    description: "새로운 크롬 브라우저 창을 엽니다",
  },
  {
    id: "browser-navigate",
    name: "URL 열기",
    category: "브라우저 제어",
    color: "bg-blue-500",
    icon: <Chrome className="w-4 h-4" />,
    inputs: [{ name: "url", type: "text", placeholder: "https://example.com" }],
    description: "지정된 URL로 이동합니다",
  },
  {
    id: "browser-click",
    name: "요소 클릭",
    category: "브라우저 제어",
    color: "bg-blue-500",
    icon: <Chrome className="w-4 h-4" />,
    inputs: [{ name: "selector", type: "text", placeholder: "#button-id" }],
    description: "CSS 셀렉터로 요소를 찾아 클릭합니다",
  },
  {
    id: "browser-input",
    name: "텍스트 입력",
    category: "브라우저 제어",
    color: "bg-blue-500",
    icon: <Chrome className="w-4 h-4" />,
    inputs: [
      { name: "selector", type: "text", placeholder: "#input-field" },
      { name: "text", type: "text", placeholder: "입력할 텍스트" },
    ],
    description: "지정된 입력 필드에 텍스트를 입력합니다",
  },
  {
    id: "browser-wait",
    name: "페이지 로드 대기",
    category: "브라우저 제어",
    color: "bg-blue-500",
    icon: <Chrome className="w-4 h-4" />,
    inputs: [{ name: "seconds", type: "number", placeholder: "3" }],
    description: "지정된 시간만큼 대기합니다",
  },

  /* ---------- 마우스/키보드 ---------- */
  {
    id: "mouse-move",
    name: "마우스 이동",
    category: "마우스/키보드",
    color: "bg-green-500",
    icon: <Mouse className="w-4 h-4" />,
    inputs: [
      { name: "x", type: "number", placeholder: "100" },
      { name: "y", type: "number", placeholder: "200" },
    ],
    description: "마우스를 지정된 좌표로 이동합니다",
  },
  {
    id: "mouse-click",
    name: "마우스 클릭",
    category: "마우스/키보드",
    color: "bg-green-500",
    icon: <Mouse className="w-4 h-4" />,
    description: "현재 마우스 위치에서 클릭합니다",
  },
  {
    id: "keyboard-input",
    name: "키보드 입력",
    category: "마우스/키보드",
    color: "bg-green-500",
    icon: <Mouse className="w-4 h-4" />,
    inputs: [{ name: "keys", type: "text", placeholder: "Ctrl+C" }],
    description: "지정된 키를 입력합니다",
  },

  /* ---------- 파일/문서 ---------- */
  {
    id: "file-open",
    name: "파일 열기",
    category: "파일/문서 처리",
    color: "bg-yellow-500",
    icon: <FileText className="w-4 h-4" />,
    inputs: [{ name: "path", type: "text", placeholder: "C:\\Documents\\file.txt" }],
    description: "로컬 파일을 엽니다",
  },
  {
    id: "screenshot",
    name: "스크린샷 저장",
    category: "파일/문서 처리",
    color: "bg-yellow-500",
    icon: <FileText className="w-4 h-4" />,
    inputs: [{ name: "filename", type: "text", placeholder: "screenshot.png" }],
    description: "현재 화면을 캡처하여 저장합니다",
  },
  {
    id: "excel-read",
    name: "엑셀 읽기",
    category: "파일/문서 처리",
    color: "bg-yellow-500",
    icon: <FileText className="w-4 h-4" />,
    inputs: [
      { name: "path", type: "text", placeholder: "data.xlsx" },
      { name: "sheet", type: "text", placeholder: "Sheet1" },
      { name: "cell", type: "text", placeholder: "A1" },
    ],
    description: "엑셀 파일의 특정 셀을 읽습니다",
  },

  /* ---------- 이메일 ---------- */
  {
    id: "email-send",
    name: "메일 보내기",
    category: "이메일/알림",
    color: "bg-red-500",
    icon: <Mail className="w-4 h-4" />,
    inputs: [
      { name: "to", type: "text", placeholder: "user@example.com" },
      { name: "subject", type: "text", placeholder: "제목" },
      { name: "body", type: "textarea", placeholder: "메일 내용" },
    ],
    description: "SMTP를 통해 이메일을 발송합니다",
  },

  /* ---------- 반복 ---------- */
  {
    id: "loop-repeat",
    name: "반복",
    category: "조건/반복",
    color: "bg-purple-500",
    icon: <RotateCcw className="w-4 h-4" />,
    inputs: [{ name: "count", type: "number", placeholder: "5" }],
    description: "지정된 횟수만큼 반복합니다",
  },
  
  /* ---------- 스케줄링 ---------- */
  {
    id: "schedule-daily",
    name: "매일 실행",
    category: "스케줄링",
    color: "bg-indigo-500",
    icon: <RotateCcw className="w-4 h-4" />,
    inputs: [
      { name: "hour", type: "number", placeholder: "9" },
      { name: "minute", type: "number", placeholder: "0" },
    ],
    description: "매일 지정된 시간에 실행합니다",
    blockType: "start",
  },
  {
    id: "schedule-time",
    name: "특정 시간 실행",
    category: "스케줄링",
    color: "bg-indigo-500",
    icon: <RotateCcw className="w-4 h-4" />,
    inputs: [
      { name: "hour", type: "number", placeholder: "9" },
      { name: "minute", type: "number", placeholder: "0" },
    ],
    description: "지정된 시간에 한 번 실행합니다",
    blockType: "start",
  },
]

/* ------------------------------------------------------------------------ */
/*                             PAGE COMPONENT                               */
/* ------------------------------------------------------------------------ */

export default function AutomationBlockPage() {
  /* ---- 상태 ---- */
  const [placedBlocks, setPlacedBlocks] = useState<PlacedBlock[]>([])
  const [selectedCategory, setSelectedCategory] = useState("전체")
  const [logs, setLogs] = useState<string[]>([])
  const [draggedBlock, setDraggedBlock] = useState<BlockType | null>(null)
  const [connections, setConnections] = useState<Connection[]>([])
  const [isAIProcessing, setIsAIProcessing] = useState(false)
  const [isLoggedIn, setIsLoggedIn] = useState<boolean | null>(null) // null = 확인 중

  const [draggingBlockId, setDraggingBlockId] = useState<string | null>(null)
  const [snapTargetId, setSnapTargetId] = useState<string | null>(null)
  const [blockConnections, setBlockConnections] = useState<Record<string, string[]>>({})
  const [snapAnimations, setSnapAnimations] = useState<Set<string>>(new Set())
  const [blockHeights, setBlockHeights] = useState<Record<string, number>>({})
  
  // 템플릿 저장/로드 모달 상태
  const [saveDialogOpen, setSaveDialogOpen] = useState(false)
  const [loadDialogOpen, setLoadDialogOpen] = useState(false)
  const [templateTitle, setTemplateTitle] = useState("")
  const [templateDescription, setTemplateDescription] = useState("")
  const [loadTemplateId, setLoadTemplateId] = useState("")
  const [myTemplates, setMyTemplates] = useState<Array<{templateId: number, title: string, description: string, status: string, createdAt: string | null}>>([])
  const [loadingTemplates, setLoadingTemplates] = useState(false)

  const workspaceRef = useRef<HTMLDivElement>(null)
  const lastPositionRef = useRef<{ [key: string]: { x: number; y: number } }>({})
  const aiGenerator = new AIBlockGenerator(blockLibrary)

  // 로그인 상태 확인
  useEffect(() => {
    const checkLoginStatus = async () => {
      try {
        const apiUrl = process.env.NEXT_PUBLIC_API_URL || 'http://localhost:8082';
        const response = await fetch(`${apiUrl}/api/marketplace/check-auth`, {
          method: 'GET',
          credentials: 'include',
        })
        setIsLoggedIn(response.ok)
      } catch (error) {
        setIsLoggedIn(false)
      }
    }
    checkLoginStatus()
  }, [])

  // 템플릿 ID로 직접 로드하는 함수
  const loadTemplateById = useCallback(async (templateId: string) => {
    try {
      setLogs((p) => [...p, `📥 템플릿 로드 중... (ID: ${templateId})`])

      const apiUrl = process.env.NEXT_PUBLIC_API_URL || 'http://localhost:8082';
      const response = await fetch(`${apiUrl}/api/marketplace/templates/${templateId}`, {
        credentials: 'include',
      })

      if (!response.ok) {
        if (response.status === 404) {
          throw new Error('템플릿을 찾을 수 없습니다. ID를 확인해주세요.')
        }
        if (response.status === 401) {
          setIsLoggedIn(false)
          throw new Error('로그인이 필요합니다.')
        }
        const errorData = await response.json().catch(() => ({ error: 'Unknown error' }))
        throw new Error(errorData.error || 'Failed to load template')
      }

      const data = await response.json()
      
      if (!data.blocks || !Array.isArray(data.blocks) || data.blocks.length === 0) {
        throw new Error('템플릿에 블록이 없습니다.')
      }

      // 기존 블록 초기화 및 새 블록 로드
      setPlacedBlocks(data.blocks)
      setBlockConnections({})
      setBlockHeights({})
      
      // 블록 연결 복원
      const connections: Record<string, string[]> = {}
      
      // 1. blockConnections가 직접 저장된 경우 (최신 형식)
      if (data.blockConnections && typeof data.blockConnections === 'object') {
        Object.assign(connections, data.blockConnections)
      }
      
      // 2. 각 블록의 connections.next를 확인
      data.blocks.forEach((block: PlacedBlock) => {
        if (block.connections?.next) {
          if (!connections[block.id]) {
            connections[block.id] = []
          }
          if (!connections[block.id].includes(block.connections.next as string)) {
            connections[block.id].push(block.connections.next as string)
          }
        }
      })
      
      // 3. 블록 간 연결 정보가 없으면 순서대로 연결 (fallback)
      if (Object.keys(connections).length === 0 && data.blocks.length > 1) {
        for (let i = 0; i < data.blocks.length - 1; i++) {
          if (!connections[data.blocks[i].id]) {
            connections[data.blocks[i].id] = []
          }
          connections[data.blocks[i].id].push(data.blocks[i + 1].id)
        }
      }
      
      setBlockConnections(connections)

      setLogs((p) => [...p, `✅ 템플릿 로드 완료! (제목: ${data.title || '제목 없음'})`])
    } catch (error: any) {
      setLogs((p) => [...p, `❌ 템플릿 로드 실패: ${error.message}`])
      alert(`템플릿 로드 실패: ${error.message}`)
      throw error // 에러를 다시 throw하여 호출자가 처리할 수 있도록
    }
  }, [])

  // URL 쿼리 파라미터에서 loadTemplate 읽어서 자동 로드
  useEffect(() => {
    // 클라이언트 사이드에서만 실행
    if (typeof window === 'undefined') return

    const params = new URLSearchParams(window.location.search)
    const loadTemplateId = params.get('loadTemplate')
    
    if (loadTemplateId && isLoggedIn !== null) {
      // 로그인 상태 확인 후 템플릿 로드
      if (isLoggedIn) {
        loadTemplateById(loadTemplateId)
        // URL에서 쿼리 파라미터 제거 (히스토리 업데이트)
        const newUrl = window.location.pathname
        window.history.replaceState({}, '', newUrl)
      } else {
        // 로그인되지 않은 경우 로그인 페이지로 리다이렉트
        const apiUrl = process.env.NEXT_PUBLIC_API_URL || 'http://localhost:8082';
        window.location.href = `${apiUrl}/login?redirect=${encodeURIComponent(window.location.href)}`
      }
    }
  }, [isLoggedIn, loadTemplateById])

  /* ---- 스냅 기능 ---- */

  const SNAP_DISTANCE = 60

  const findSnapTarget = (draggedBlock: PlacedBlock): string | null => {
    for (const block of placedBlocks) {
      if (block.id === draggedBlock.id) continue

      const childrenIds = getAllConnectedBlocks(draggedBlock.id)
      if (childrenIds.includes(block.id)) continue

      const blockHeight = blockHeights[block.id] || 120
      const horizontalDistance = Math.abs(block.x - draggedBlock.x)
      const verticalDistance = Math.abs(block.y + blockHeight + 10 - draggedBlock.y)

      if (horizontalDistance < SNAP_DISTANCE && verticalDistance < SNAP_DISTANCE) {
        return block.id
      }
    }
    return null
  }

  const snapBlockToTarget = (draggedBlockId: string, targetBlockId: string) => {

    setBlockConnections((prev) => {
      const newConnections = { ...prev }
      Object.keys(newConnections).forEach((parentId) => {
        newConnections[parentId] =
            newConnections[parentId].filter((childId) => childId !== draggedBlockId)
        if (newConnections[parentId].length === 0) delete newConnections[parentId]
      })

      if (!newConnections[targetBlockId]) newConnections[targetBlockId] = []
      newConnections[targetBlockId].push(draggedBlockId)

      return newConnections
    })

    setPlacedBlocks((prev) => {
      const targetBlock = prev.find((b) => b.id === targetBlockId)
      if (!targetBlock) return prev

      const targetHeight = blockHeights[targetBlockId] || 120
      const newY = targetBlock.y + targetHeight + 8

      return prev.map((block) =>
          block.id === draggedBlockId
              ? {
                ...block,
                x: targetBlock.x,
                y: newY,
              }
              : block,
      )
    })

    setTimeout(() => {
      repositionChildrenRecursively(draggedBlockId)
    }, 0)

    setSnapAnimations((prev) => new Set([...prev, draggedBlockId, targetBlockId]))
    setTimeout(() => {
      setSnapAnimations((prev) => {
        const ns = new Set(prev)
        ns.delete(draggedBlockId)
        ns.delete(targetBlockId)
        return ns
      })
    }, 500)
  }

  const getAllConnectedBlocks = (blockId: string): string[] => {
    const result: string[] = []
    const queue: string[] = [blockId]
    const visited = new Set<string>()

    while (queue.length) {
      const current = queue.shift()!
      if (visited.has(current)) continue
      visited.add(current)

      const children = blockConnections[current] || []
      children.forEach((c) => {
        if (!visited.has(c)) {
          result.push(c)
          queue.push(c)
        }
      })
    }
    return result
  }

  const moveConnectedBlocks = (movedBlockId: string, dx: number, dy: number) => {
    const connectedIds = getAllConnectedBlocks(movedBlockId)
    if (!connectedIds.length) return

    setPlacedBlocks((prev) =>
        prev.map((block) =>
            connectedIds.includes(block.id)
                ? { ...block, x: block.x + dx, y: block.y + dy }
                : block,
        ),
    )
  }

  const repositionChildrenRecursively = useCallback(
      (parentId: string, startY?: number) => {
        const children = blockConnections[parentId] || []
        if (!children.length) return

        setPlacedBlocks((prev) => {
          const parent = prev.find((b) => b.id === parentId)
          if (!parent) return prev

          const parentH = blockHeights[parentId] || 120
          const updated = [...prev]

          let currentY = startY ?? parent.y + parentH + 8

          children.forEach((childId) => {
            const idx = updated.findIndex((b) => b.id === childId)
            if (idx !== -1) {
              updated[idx] = {
                ...updated[idx],
                x: parent.x,
                y: currentY,
              }

              const childH = blockHeights[childId] || 120

              const grand = blockConnections[childId] || []
              if (grand.length) {
                const tmp = repositionChildrenRecursivelySync(
                    childId,
                    currentY + childH + 8,
                    updated,
                )
                tmp.forEach((t) => {
                  const tIdx = updated.findIndex((b) => b.id === t.id)
                  if (tIdx !== -1) updated[tIdx] = t
                })
              }

              const chainHeight = getChainHeight(childId, updated)
              currentY += chainHeight + 8
            }
          })

          return updated
        })
      },
      [blockConnections, blockHeights],
  )

  const repositionChildrenRecursivelySync = (
      parentId: string,
      startY: number,
      blocks: PlacedBlock[],
  ): PlacedBlock[] => {
    const children = blockConnections[parentId] || []
    if (!children.length) return blocks

    const parent = blocks.find((b) => b.id === parentId)
    if (!parent) return blocks

    let updated = [...blocks]
    let currentY = startY

    children.forEach((childId) => {
      const idx = updated.findIndex((b) => b.id === childId)
      if (idx !== -1) {
        updated[idx] = { ...updated[idx], x: parent.x, y: currentY }

        const childH = blockHeights[childId] || 120
        const grand = blockConnections[childId] || []
        if (grand.length) {
          updated = repositionChildrenRecursivelySync(
              childId,
              currentY + childH + 8,
              updated,
          )
        }

        const chainH = getChainHeight(childId, updated)
        currentY += chainH + 8
      }
    })

    return updated
  }

  const getChainHeight = (blockId: string, blocks: PlacedBlock[]) => {
    const blk = blocks.find((b) => b.id === blockId)
    if (!blk) return 0

    const h = blockHeights[blockId] || 120
    const children = blockConnections[blockId] || []
    if (!children.length) return h

    return (
        h +
        children.reduce((sum, c) => sum + getChainHeight(c, blocks) + 8, 0)
    )
  }

  const handleDragStart = (block: BlockType) => setDraggedBlock(block)
  const handleDragOver = (e: React.DragEvent) => e.preventDefault()

  const handleDrop = (e: React.DragEvent) => {
    e.preventDefault()
    if (!draggedBlock || !workspaceRef.current) return

    const rect = workspaceRef.current.getBoundingClientRect()

    const newBlock: PlacedBlock = {
      id: `${draggedBlock.id}-${Date.now()}`,
      type: draggedBlock.id,
      x: e.clientX - rect.left,
      y: e.clientY - rect.top,
      inputs: {},
      connections: {},
    }

    setPlacedBlocks((prev) => [...prev, newBlock])
    setDraggedBlock(null)
  }

  const handleBlockDragStart = (blockId: string) => {
    setDraggingBlockId(blockId)

    setBlockConnections((prev) => {
      const nc = { ...prev }
      Object.keys(nc).forEach((p) => {
        nc[p] = nc[p].filter((c) => c !== blockId)
        if (!nc[p].length) delete nc[p]
      })
      return nc
    })
  }

  const handleBlockDragEnd = (blockId: string) => {
    if (snapTargetId) {
      snapBlockToTarget(blockId, snapTargetId)
      setSnapTargetId(null)
    }
    setDraggingBlockId(null)
  }

  const handleBlockPositionChange = (blockId: string, newX: number, newY: number) => {
    const old = placedBlocks.find((b) => b.id === blockId)
    if (!old) return

    if (!lastPositionRef.current[blockId])
      lastPositionRef.current[blockId] = { x: old.x, y: old.y }

    const last = lastPositionRef.current[blockId]
    const dx = newX - last.x
    const dy = newY - last.y

    lastPositionRef.current[blockId] = { x: newX, y: newY }

    setPlacedBlocks((prev) =>
        prev.map((b) => (b.id === blockId ? { ...b, x: newX, y: newY } : b)),
    )

    moveConnectedBlocks(blockId, dx, dy)

    if (draggingBlockId === blockId) {
      const dragged = { ...old, x: newX, y: newY }
      const target = findSnapTarget(dragged)
      setSnapTargetId(target)
    }
  }

  const handleBlockHeightChange = useCallback(
      (blockId: string, height: number) => {
        if (draggingBlockId) return

        const prevH = blockHeights[blockId]

        setBlockHeights((prev) =>
            prev[blockId] === height ? prev : { ...prev, [blockId]: height },
        )

        if (prevH !== undefined && prevH !== height) {
          setTimeout(() => {
            repositionChildrenRecursively(blockId)
          }, 0)
        }
      },
      [blockHeights, draggingBlockId, repositionChildrenRecursively],
  )

  const handleAIGeneration = async (instruction: string) => {
    setIsAIProcessing(true)
    setLogs((p) => [...p, `🤖 "${instruction}" 분석 중 …`])
    await new Promise((r) => setTimeout(r, 1500))

    try {
      const generated = await aiGenerator.parseNaturalLanguage(instruction)

      if (generated.length > 1) {
        const nc: Record<string, string[]> = {}
        for (let i = 0; i < generated.length - 1; i++)
          nc[generated[i].id] = [generated[i + 1].id]

        setBlockConnections((prev) => ({ ...prev, ...nc }))

        setSnapAnimations(new Set(generated.map((b) => b.id)))
        setTimeout(() => setSnapAnimations(new Set()), 800)
      }

      setPlacedBlocks((p) => [...p, ...generated])
      setLogs((p) => [...p, `✅ ${generated.length}개 블록 생성 완료!`])
    } catch (e) {
      setLogs((p) => [...p, `❌ AI 오류: ${String(e)}`])
    }

    setIsAIProcessing(false)
  }

  const handleExportPython = async () => {
    if (!placedBlocks.length) return

    try {
      setLogs((p) => [...p, '🐍 파이썬 코드 생성 중...'])

      const apiUrl = process.env.NEXT_PUBLIC_API_URL || 'http://localhost:8082';
      const response = await fetch(`${apiUrl}/api/marketplace/generate-python`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
        },
        credentials: 'include', // 세션 쿠키 전달
        body: JSON.stringify({
          blocks: placedBlocks,
          blockTypes: blockLibrary,
        }),
      })

      if (!response.ok) {
        throw new Error('Failed to generate Python code')
      }

      const data = await response.json()
      const pythonCode = data.code

      // 다운로드
      const blob = new Blob([pythonCode], { type: 'text/python' })
      const url = URL.createObjectURL(blob)
      const a = document.createElement('a')
      a.href = url
      a.download = `automation_${Date.now()}.py`
      document.body.appendChild(a)
      a.click()
      document.body.removeChild(a)
      URL.revokeObjectURL(url)

      setLogs((p) => [...p, '✅ 파이썬 코드 생성 및 다운로드 완료'])
    } catch (error: any) {
      setLogs((p) => [...p, `❌ 파이썬 코드 생성 실패: ${error.message}`])
    }
  }

  const handleSaveTemplate = async () => {
    if (!placedBlocks.length) {
      setLogs((p) => [...p, '⚠️ 저장할 블록이 없습니다.'])
      return
    }
    
    // 로그인 상태가 확인되지 않았으면 먼저 확인
    if (isLoggedIn === null) {
      try {
        const apiUrl = process.env.NEXT_PUBLIC_API_URL || 'http://localhost:8082';
        const response = await fetch(`${apiUrl}/api/marketplace/check-auth`, {
          method: 'GET',
          credentials: 'include',
        })
        const isAuth = response.ok
        setIsLoggedIn(isAuth)
        
        if (!isAuth) {
          if (confirm('템플릿 저장을 위해 로그인이 필요합니다. 로그인 페이지로 이동하시겠습니까?')) {
            window.location.href = `${apiUrl}/login`
          }
          return
        }
      } catch (error) {
        setIsLoggedIn(false)
        const apiUrl = process.env.NEXT_PUBLIC_API_URL || 'http://localhost:8082';
        if (confirm('템플릿 저장을 위해 로그인이 필요합니다. 로그인 페이지로 이동하시겠습니까?')) {
          window.location.href = `${apiUrl}/login`
        }
        return
      }
    }
    
    // 로그인 확인
    if (isLoggedIn === false) {
      const apiUrl = process.env.NEXT_PUBLIC_API_URL || 'http://localhost:8082';
      if (confirm('템플릿 저장을 위해 로그인이 필요합니다. 로그인 페이지로 이동하시겠습니까?')) {
        window.location.href = `${apiUrl}/login`
      }
      return
    }
    
    // 로그인된 상태이므로 모달 열기
    setTemplateTitle("")
    setTemplateDescription("")
    setSaveDialogOpen(true)
  }
  
  const handleSaveTemplateConfirm = async () => {
    if (!templateTitle.trim()) {
      alert('템플릿 제목을 입력해주세요.')
      return
    }

    try {
      setLogs((p) => [...p, '💾 템플릿 저장 중...'])
      setSaveDialogOpen(false)

      const apiUrl = process.env.NEXT_PUBLIC_API_URL || 'http://localhost:8082';
      const response = await fetch(`${apiUrl}/api/marketplace/templates`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
        },
        credentials: 'include',
        body: JSON.stringify({
          title: templateTitle.trim(),
          description: templateDescription.trim(),
          blocks: placedBlocks,
          blockConnections: blockConnections, // 블록 연결 정보도 함께 저장
        }),
      })

      if (!response.ok) {
        if (response.status === 401) {
          // 로그인 필요
          setIsLoggedIn(false)
          if (confirm('로그인이 필요합니다. 로그인 페이지로 이동하시겠습니까?')) {
            window.location.href = `${apiUrl}/login`
          }
          return
        }
        const errorData = await response.json().catch(() => ({ error: 'Unknown error' }))
        throw new Error(errorData.error || 'Failed to save template')
      }

      const data = await response.json()
      setLogs((p) => [...p, `✅ 템플릿 저장 완료! (ID: ${data.templateId})`])
      
      if (confirm('템플릿이 저장되었습니다. 마켓플레이스에서 확인하시겠습니까?')) {
        window.location.href = `${apiUrl}/marketplace/post/${data.templateId}`
      }
    } catch (error: any) {
      setLogs((p) => [...p, `❌ 템플릿 저장 실패: ${error.message}`])
      alert(`템플릿 저장 실패: ${error.message}`)
    }
  }

  const handleLoadTemplate = async () => {
    // 로그인 확인
    if (!isLoggedIn) {
      if (confirm('로그인이 필요합니다. 로그인 페이지로 이동하시겠습니까?')) {
        const apiUrl = process.env.NEXT_PUBLIC_API_URL || 'http://localhost:8082';
        window.location.href = `${apiUrl}/login`
      }
      return
    }

    setLoadTemplateId("")
    setLoadDialogOpen(true)
    
    // 사용자의 템플릿 목록 불러오기
    try {
      setLoadingTemplates(true)
      const apiUrl = process.env.NEXT_PUBLIC_API_URL || 'http://localhost:8082';
      const response = await fetch(`${apiUrl}/api/marketplace/my-templates`, {
        credentials: 'include',
      })

      if (!response.ok) {
        if (response.status === 401) {
          setIsLoggedIn(false)
          alert('로그인이 필요합니다.')
          return
        }
        throw new Error('템플릿 목록을 불러오는데 실패했습니다.')
      }

      const data = await response.json()
      setMyTemplates(data.templates || [])
    } catch (error: any) {
      console.error('템플릿 목록 불러오기 실패:', error)
      alert(`템플릿 목록을 불러오는데 실패했습니다: ${error.message}`)
    } finally {
      setLoadingTemplates(false)
    }
  }
  
  const handleLoadTemplateConfirm = async () => {
    const templateId = loadTemplateId.trim()
    if (!templateId) {
      alert('템플릿 ID를 입력해주세요.')
      return
    }

    setLoadDialogOpen(false)
    try {
      await loadTemplateById(templateId)
    } catch (error: any) {
      // 에러 발생 시 모달 다시 열기
      setLoadDialogOpen(true)
    }
  }

  // 블록 실행 순서 결정 (연결된 순서대로)
  const getExecutionOrder = (): PlacedBlock[] => {
    if (placedBlocks.length === 0) return []
    
    // 연결되지 않은 블록들 찾기 (시작 블록)
    const startBlocks = placedBlocks.filter(block => {
      return !Object.values(blockConnections).some(children => children.includes(block.id))
    })
    
    if (startBlocks.length === 0) {
      // 연결이 없으면 기존 순서대로
      return placedBlocks
    }
    
    // 각 시작 블록부터 연결된 블록들을 순서대로 수집
    const ordered: PlacedBlock[] = []
    const visited = new Set<string>()
    
    const traverse = (blockId: string) => {
      if (visited.has(blockId)) return
      visited.add(blockId)
      
      const block = placedBlocks.find(b => b.id === blockId)
      if (block) {
        ordered.push(block)
        const children = blockConnections[blockId] || []
        children.forEach(childId => traverse(childId))
      }
    }
    
    startBlocks.forEach(startBlock => traverse(startBlock.id))
    
    // 연결되지 않은 블록들 추가
    placedBlocks.forEach(block => {
      if (!visited.has(block.id)) {
        ordered.push(block)
      }
    })
    
    return ordered
  }


  const categories = ["전체", ...new Set(blockLibrary.map((b) => b.category))]

  return (
      <div className="h-screen flex flex-col bg-gray-50">

        {/* ⭐ 헤더 전체 */}
        <header className="bg-white border-b p-4 flex items-center justify-between relative">
          {/* 왼쪽 제목 */}
          <h1 className="text-2xl font-bold">🧱 레고 스타일 블록 코딩</h1>

          {/* ⭐ 중앙 고정된 커뮤니티 버튼 */}
          <Button
              asChild
              className="
    absolute left-1/2 -translate-x-1/2
    h-10
    min-w-[140px]              /* ← 좌우 넓이를 확실히 확보하는 부분 */
    rounded-md                 /* ← 네모 모양 */
    bg-gradient-to-r from-emerald-500 to-green-600
    text-white font-semibold shadow-sm hover:shadow-md
    hover:from-emerald-600 hover:to-green-700
    border border-emerald-400/70
    flex items-center justify-center gap-2 transition-all
  "
          >
            <Link href="/marketplace">
              <Users className="w-4 h-4" />
              <span>커뮤니티</span>

            </Link>
          </Button>



          {/* 오른쪽 버튼들 */}
          <div className="flex gap-2">
            <Button
              variant="outline"
              onClick={handleExportPython}
              disabled={!placedBlocks.length}
            >
              <Download className="w-4 h-4 mr-1" /> Python 내보내기
            </Button>
            <Button
              variant="outline"
              onClick={handleSaveTemplate}
              disabled={!placedBlocks.length}
              className="bg-blue-600 text-white hover:bg-blue-700"
            >
              <FileText className="w-4 h-4 mr-1" /> 템플릿 저장
            </Button>
            <Button
              variant="outline"
              onClick={handleLoadTemplate}
              className="bg-purple-600 text-white hover:bg-purple-700"
            >
              <Upload className="w-4 h-4 mr-1" /> 템플릿 불러오기
            </Button>
          </div>
        </header>

        {/* ======================= 이하 그대로 ======================= */}

        <div className="flex flex-1 overflow-hidden">
          <aside className="w-80 border-r bg-white flex flex-col">
            <div className="p-4 border-b">
              <NaturalLanguageInput
                  onGenerateBlocks={handleAIGeneration}
                  isProcessing={isAIProcessing}
              />
              <h2 className="font-semibold mb-2">🧱 레고 블록 라이브러리</h2>
              <div className="flex flex-wrap gap-1 mb-3">
                {categories.map((c) => (
                    <Button
                        key={c}
                        size="sm"
                        variant={c === selectedCategory ? "default" : "outline"}
                        onClick={() => setSelectedCategory(c)}
                        className="text-xs"
                    >
                      {c}
                    </Button>
                ))}
              </div>

              <ScrollArea className="h-[calc(100vh-300px)] pr-2">
                {blockLibrary
                    .filter((b) => selectedCategory === "전체" || b.category === selectedCategory)
                    .map((b) => (
                        <Card
                            key={b.id}
                            draggable
                            onDragStart={() => handleDragStart(b)}
                            className={`p-3 mb-2 cursor-grab active:cursor-grabbing ${b.color} text-white hover:scale-105 transition-transform relative`}
                        >
                          <div className="absolute -top-1 left-1/2 -translate-x-1/2 w-6 h-2 bg-white/30 rounded-t-md" />
                          <div className="absolute -bottom-1 left-1/2 -translate-x-1/2 w-6 h-2 bg-white/30 rounded-b-md" />

                          <div className="flex gap-2 items-center">
                            {b.icon}
                            <span className="text-sm">{b.name}</span>
                            <HelpCircle className="w-3 h-3 ml-auto opacity-70" />
                          </div>
                        </Card>
                    ))}
              </ScrollArea>
            </div>
          </aside>

          <main
              className="flex-1 relative overflow-hidden"
              ref={workspaceRef}
              onDragOver={handleDragOver}
              onDrop={handleDrop}
          >
            <BlockConnection connections={connections} workspaceRef={workspaceRef} />

            {placedBlocks.length === 0 && (
                <div className="absolute inset-0 flex items-center justify-center text-gray-400 select-none">
                  <div className="text-center">
                    <div className="text-6xl mb-4">🧱</div>
                    <p className="text-lg">레고 블록을 드래그하거나 자연어로 지시해 보세요!</p>
                    <p className="text-sm opacity-70 mt-2">
                      블록을 다른 블록 아래로 가져가면 자동으로 ‘딸깍’ 연결됩니다
                    </p>
                    <div className="text-xs opacity-50 mt-3">
                      💡 연결된 블록들은 하나의 구조물처럼 함께 이동합니다.
                    </div>
                  </div>
                </div>
            )}

            {placedBlocks.map((pb) => {
              const meta = blockLibrary.find((b) => b.id === pb.type)!
              const connectedBlocks = (blockConnections[pb.id] || [])
                  .map((id) => placedBlocks.find((b) => b.id === id)!)
                  .filter(Boolean)

              const isConnectedToTop = Object.values(blockConnections).some((c) =>
                  c.includes(pb.id),
              )
              const isConnectedToBottom = connectedBlocks.length > 0

              return (
                  <EnhancedBlock
                      key={pb.id}
                      block={pb}
                      blockType={meta}
                      onInputChange={(name, value) =>
                          setPlacedBlocks((p) =>
                              p.map((blk) =>
                                  blk.id === pb.id
                                      ? {
                                        ...blk,
                                        inputs: { ...blk.inputs, [name]: value },
                                      }
                                      : blk,
                              ),
                          )
                      }
                      onRemove={() => {
                        setPlacedBlocks((p) => p.filter((blk) => blk.id !== pb.id))

                        setBlockConnections((prev) => {
                          const nc = { ...prev }
                          delete nc[pb.id]
                          Object.keys(nc).forEach((p) => {
                            nc[p] = nc[p].filter((id) => id !== pb.id)
                          })
                          return nc
                        })

                        setBlockHeights((prev) => {
                          const nh = { ...prev }
                          delete nh[pb.id]
                          return nh
                        })

                        delete lastPositionRef.current[pb.id]
                      }}
                      onPositionChange={(x, y) =>
                          handleBlockPositionChange(pb.id, x, y)
                      }
                      onDragStart={() => handleBlockDragStart(pb.id)}
                      onDragEnd={() => handleBlockDragEnd(pb.id)}
                      onHeightChange={handleBlockHeightChange}
                      isSnapTarget={snapTargetId === pb.id}
                      isBeingDragged={draggingBlockId === pb.id}
                      connectedBlocks={connectedBlocks}
                      isConnectedToTop={isConnectedToTop}
                      isConnectedToBottom={isConnectedToBottom}
                      onSnapAnimation={
                        snapAnimations.has(pb.id) ? () => {} : undefined
                      }
                  />
              )
            })}
          </main>

          <section className="w-72 border-l bg-gray-900 text-green-400 flex flex-col">
            <header className="p-2 border-b border-gray-700 flex items-center justify-between">
              <span className="font-semibold text-sm">🧱 레고 콘솔</span>
              <Button
                  size="sm"
                  variant="ghost"
                  onClick={() => setLogs([])}
                  className="text-green-400"
              >
                Clear
              </Button>
            </header>

            <ScrollArea className="p-2 flex-1">
              {logs.map((l, i) => (
                  <div key={i} className="text-xs mb-1">
                    {l}
                  </div>
              ))}
            </ScrollArea>
          </section>
        </div>

        {/* 템플릿 저장 모달 */}
        <Dialog open={saveDialogOpen} onOpenChange={setSaveDialogOpen}>
          <DialogContent>
            <DialogHeader>
              <DialogTitle>템플릿 저장</DialogTitle>
              <DialogDescription>
                현재 블록 구성을 템플릿으로 저장합니다.
              </DialogDescription>
            </DialogHeader>
            <div className="space-y-4 py-4">
              <div className="space-y-2">
                <Label htmlFor="template-title">제목 *</Label>
                <Input
                  id="template-title"
                  value={templateTitle}
                  onChange={(e) => setTemplateTitle(e.target.value)}
                  placeholder="템플릿 제목을 입력하세요"
                />
              </div>
              <div className="space-y-2">
                <Label htmlFor="template-description">설명</Label>
                <Textarea
                  id="template-description"
                  value={templateDescription}
                  onChange={(e) => setTemplateDescription(e.target.value)}
                  placeholder="템플릿 설명을 입력하세요 (선택사항)"
                  rows={3}
                />
              </div>
            </div>
            <DialogFooter>
              <Button
                variant="outline"
                onClick={() => setSaveDialogOpen(false)}
              >
                취소
              </Button>
              <Button
                onClick={handleSaveTemplateConfirm}
                className="bg-blue-600 text-white hover:bg-blue-700"
              >
                저장
              </Button>
            </DialogFooter>
          </DialogContent>
        </Dialog>

        {/* 템플릿 불러오기 모달 */}
        <Dialog open={loadDialogOpen} onOpenChange={setLoadDialogOpen}>
          <DialogContent className="max-w-2xl max-h-[80vh]">
            <DialogHeader>
              <DialogTitle>템플릿 불러오기</DialogTitle>
              <DialogDescription>
                저장한 템플릿을 선택하여 블록 구성을 불러옵니다.
              </DialogDescription>
            </DialogHeader>
            <div className="space-y-4 py-4">
              {loadingTemplates ? (
                <div className="text-center py-8 text-gray-500">
                  템플릿 목록을 불러오는 중...
                </div>
              ) : myTemplates.length === 0 ? (
                <div className="text-center py-8 text-gray-500">
                  저장한 템플릿이 없습니다.
                </div>
              ) : (
                <ScrollArea className="h-[400px] pr-4">
                  <div className="space-y-2">
                    {myTemplates.map((template) => (
                      <div
                        key={template.templateId}
                        onClick={() => setLoadTemplateId(template.templateId.toString())}
                        className={`p-4 border rounded-lg cursor-pointer transition-colors ${
                          loadTemplateId === template.templateId.toString()
                            ? 'border-blue-500 bg-blue-50'
                            : 'border-gray-200 hover:border-gray-300 hover:bg-gray-50'
                        }`}
                      >
                        <div className="flex items-start justify-between">
                          <div className="flex-1">
                            <h3 className="font-semibold text-lg">{template.title}</h3>
                            {template.description && (
                              <p className="text-sm text-gray-600 mt-1 line-clamp-2">
                                {template.description}
                              </p>
                            )}
                            <div className="flex items-center gap-2 mt-2">
                              <span className={`text-xs px-2 py-1 rounded ${
                                template.status === '임시저장' ? 'bg-yellow-100 text-yellow-700' :
                                template.status === '판매중' ? 'bg-green-100 text-green-700' :
                                'bg-gray-100 text-gray-700'
                              }`}>
                                {template.status}
                              </span>
                              {template.createdAt && (
                                <span className="text-xs text-gray-500">
                                  {new Date(template.createdAt).toLocaleDateString('ko-KR')}
                                </span>
                              )}
                            </div>
                          </div>
                          {loadTemplateId === template.templateId.toString() && (
                            <div className="ml-4 text-blue-500">
                              ✓
                            </div>
                          )}
                        </div>
                      </div>
                    ))}
                  </div>
                </ScrollArea>
              )}
            </div>
            <DialogFooter>
              <Button
                variant="outline"
                onClick={() => setLoadDialogOpen(false)}
              >
                취소
              </Button>
              <Button
                onClick={handleLoadTemplateConfirm}
                disabled={!loadTemplateId || loadingTemplates}
                className="bg-purple-600 text-white hover:bg-purple-700 disabled:opacity-50"
              >
                불러오기
              </Button>
            </DialogFooter>
          </DialogContent>
        </Dialog>
      </div>
  )
}

