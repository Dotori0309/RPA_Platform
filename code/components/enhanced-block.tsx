"use client"

import type React from "react"

import { useState, useRef, useEffect } from "react"
import { Card } from "@/components/ui/card"
import { Button } from "@/components/ui/button"
import { Input } from "@/components/ui/input"
import { Label } from "@/components/ui/label"
import { Textarea } from "@/components/ui/textarea"
import { Badge } from "@/components/ui/badge"
import { ScrollArea } from "@/components/ui/scroll-area"
import { Trash2, Settings, Play, AlertCircle } from "lucide-react"
import type { PlacedBlock, BlockType } from "../types/block-types"

interface EnhancedBlockProps {
  block: PlacedBlock
  blockType: BlockType
  onInputChange: (inputName: string, value: string) => void
  onRemove: () => void
  onPositionChange: (x: number, y: number) => void
  onDragStart?: () => void
  onDragEnd?: () => void
  isExecuting?: boolean
  hasError?: boolean
  executionOrder?: number
  onConnect?: (blockId: string) => void
  isSnapTarget?: boolean
  isBeingDragged?: boolean
  connectedBlocks?: PlacedBlock[]
  isConnectedToTop?: boolean
  isConnectedToBottom?: boolean
  onSnapAnimation?: () => void
  onHeightChange?: (blockId: string, height: number) => void
}

export function EnhancedBlock({
  block,
  blockType,
  onInputChange,
  onRemove,
  onPositionChange,
  onDragStart,
  onDragEnd,
  isExecuting = false,
  hasError = false,
  executionOrder,
  onConnect,
  isSnapTarget = false,
  isBeingDragged = false,
  connectedBlocks = [],
  isConnectedToTop = false,
  isConnectedToBottom = false,
  onSnapAnimation,
  onHeightChange,
}: EnhancedBlockProps) {
  const [isDragging, setIsDragging] = useState(false)
  const [showSettings, setShowSettings] = useState(false)
  const [dragOffset, setDragOffset] = useState({ x: 0, y: 0 })
  const [snapAnimation, setSnapAnimation] = useState(false)
  const blockRef = useRef<HTMLDivElement>(null)
  const lastHeightRef = useRef<number | null>(null)
  const dragStartPosRef = useRef({ x: 0, y: 0 })
  const resizeObserverRef = useRef<ResizeObserver | null>(null)

  const handleMouseDown = (e: React.MouseEvent) => {
    if (e.target instanceof HTMLInputElement || e.target instanceof HTMLTextAreaElement) return

    setIsDragging(true)
    onDragStart?.()

    // 워크스페이스 기준으로 정확한 오프셋 계산
    const workspace = blockRef.current?.parentElement
    if (workspace && blockRef.current) {
      const workspaceRect = workspace.getBoundingClientRect()
      const blockRect = blockRef.current.getBoundingClientRect()

      // 마우스가 블록 내에서 클릭한 정확한 위치 저장
      setDragOffset({
        x: e.clientX - blockRect.left,
        y: e.clientY - blockRect.top,
      })

      // 드래그 시작 위치 저장
      dragStartPosRef.current = {
        x: block.x,
        y: block.y,
      }
    }
  }

  useEffect(() => {
    const handleMouseMove = (e: MouseEvent) => {
      if (!isDragging) return

      const workspace = blockRef.current?.parentElement
      if (!workspace) return

      const workspaceRect = workspace.getBoundingClientRect()

      // 워크스페이스 기준으로 새 위치 계산 (마우스 위치 - 오프셋)
      const newX = e.clientX - workspaceRect.left - dragOffset.x
      const newY = e.clientY - workspaceRect.top - dragOffset.y

      // 워크스페이스 경계 체크 (선택사항)
      const boundedX = Math.max(0, Math.min(newX, workspaceRect.width - 300))
      const boundedY = Math.max(0, Math.min(newY, workspaceRect.height - 100))

      onPositionChange(boundedX, boundedY)
    }

    const handleMouseUp = () => {
      if (isDragging) {
        setIsDragging(false)
        onDragEnd?.()
      }
    }

    if (isDragging) {
      document.addEventListener("mousemove", handleMouseMove)
      document.addEventListener("mouseup", handleMouseUp)

      // 드래그 중 텍스트 선택 방지
      document.body.style.userSelect = "none"
      document.body.style.cursor = "grabbing"
    }

    return () => {
      document.removeEventListener("mousemove", handleMouseMove)
      document.removeEventListener("mouseup", handleMouseUp)
      document.body.style.userSelect = ""
      document.body.style.cursor = ""
    }
  }, [isDragging, dragOffset, onPositionChange, onDragEnd])

  // ResizeObserver로 블록 크기 변경 감지
  useEffect(() => {
    if (!blockRef.current || !onHeightChange) return

    // ResizeObserver 생성
    resizeObserverRef.current = new ResizeObserver((entries) => {
      for (const entry of entries) {
        const height = entry.contentRect.height

        // 높이가 실제로 변경되었을 때만 부모에게 알림
        if (lastHeightRef.current !== height) {
          lastHeightRef.current = height
          // 약간의 지연을 주어 렌더링이 완료된 후 업데이트
          requestAnimationFrame(() => {
            onHeightChange(block.id, height)
          })
        }
      }
    })

    // 관찰 시작
    resizeObserverRef.current.observe(blockRef.current)

    return () => {
      if (resizeObserverRef.current) {
        resizeObserverRef.current.disconnect()
      }
    }
  }, [block.id, onHeightChange])

  // 스냅 애니메이션 트리거
  useEffect(() => {
    if (onSnapAnimation) {
      setSnapAnimation(true)
      setTimeout(() => setSnapAnimation(false), 300)
    }
  }, [onSnapAnimation])

  const getBlockStyle = () => {
    let baseClasses = `${blockType.color} text-white shadow-lg`

    // 드래그 중이 아닐 때만 transition 적용
    if (!isDragging && !isBeingDragged) {
      baseClasses += " transition-all duration-200"
    }

    if (isExecuting) {
      baseClasses += " ring-4 ring-green-400 ring-opacity-50 animate-pulse"
    } else if (hasError) {
      baseClasses += " ring-4 ring-red-400 ring-opacity-50"
    }

    if (isDragging || isBeingDragged) {
      baseClasses += " scale-105 rotate-1 z-50 shadow-2xl cursor-grabbing"
    } else {
      baseClasses += " cursor-grab"
    }

    if (isSnapTarget) {
      baseClasses += " ring-4 ring-yellow-400 ring-opacity-70 animate-pulse scale-105"
    }

    if (snapAnimation) {
      baseClasses += " animate-bounce"
    }

    return baseClasses
  }

  const getConnectionStyle = (isTop: boolean) => {
    const baseColor = blockType.color.replace("bg-", "")
    return isTop ? `bg-${baseColor} border-2 border-white/30` : `bg-${baseColor} border-2 border-white/30`
  }

  return (
    <div
      ref={blockRef}
      className="absolute select-none"
      style={{
        left: block.x,
        top: block.y,
        // 드래그 중에는 will-change로 성능 최적화
        willChange: isDragging ? "transform" : "auto",
      }}
      onMouseDown={handleMouseDown}
    >
      {/* 상단 연결부 (홈 - 들어가는 부분) */}
      <div className="absolute -top-3 left-1/2 transform -translate-x-1/2 z-10 pointer-events-none">
        <div className={`w-12 h-6 rounded-t-xl ${getConnectionStyle(true)} relative overflow-hidden`}>
          {/* 레고 스타일 홈 */}
          <div className="absolute inset-x-2 top-1 bottom-0 bg-black/20 rounded-t-lg"></div>
          <div className="absolute inset-x-3 top-2 bottom-0 bg-black/30 rounded-t-md"></div>

          {/* 연결 상태 표시 */}
          {isConnectedToTop && <div className="absolute inset-0 bg-green-400/30 rounded-t-xl animate-pulse"></div>}

          {/* 스냅 타겟일 때 효과 */}
          {isSnapTarget && <div className="absolute inset-0 bg-yellow-400/50 rounded-t-xl animate-ping"></div>}
        </div>
      </div>

      <Card className={`p-4 min-w-64 max-w-sm relative ${getBlockStyle()}`}>
        {/* 블록 헤더 */}
        <div className="flex items-center justify-between mb-3">
          <div className="flex items-center gap-2">
            {blockType.icon}
            <span className="font-medium text-sm">{blockType.name}</span>
            {executionOrder && (
              <Badge variant="secondary" className="bg-white/20 text-white text-xs">
                #{executionOrder}
              </Badge>
            )}
          </div>
          <div className="flex items-center gap-1">
            {hasError && <AlertCircle className="w-4 h-4 text-red-300" />}
            {isExecuting && <Play className="w-4 h-4 text-green-300 animate-spin" />}
            <Button
              size="sm"
              variant="ghost"
              onClick={(e) => {
                e.stopPropagation()
                setShowSettings(!showSettings)
              }}
              className="text-white hover:bg-white/20 h-6 w-6 p-0"
            >
              <Settings className="w-3 h-3" />
            </Button>
            <Button
              size="sm"
              variant="ghost"
              onClick={(e) => {
                e.stopPropagation()
                onRemove()
              }}
              className="text-white hover:bg-white/20 h-6 w-6 p-0"
            >
              <Trash2 className="w-3 h-3" />
            </Button>
          </div>
        </div>

        {/* 블록 설명 */}
        <p className="text-xs opacity-75 mb-3">{blockType.description}</p>

        {/* 입력 필드 - 스크롤 가능하게 개선 */}
        {blockType.inputs && blockType.inputs.length > 0 && (
          <div
            className={`transition-all duration-300 overflow-hidden ${
              showSettings ? "max-h-[400px] opacity-100" : "max-h-0 opacity-0"
            }`}
          >
            <ScrollArea className="h-auto max-h-[350px] pr-3">
              <div className="space-y-3 pb-2">
                {blockType.inputs.map((input) => (
                  <div key={input.name} className="space-y-1">
                    <Label className="text-xs text-white/90 font-medium">{input.name}</Label>
                    {input.type === "textarea" ? (
                      <Textarea
                        placeholder={input.placeholder}
                        value={block.inputs[input.name] || ""}
                        onChange={(e) => onInputChange(input.name, e.target.value)}
                        className="bg-white/20 border-white/30 text-white placeholder:text-white/60 text-sm min-h-[80px] resize-none focus:ring-2 focus:ring-white/50"
                        rows={3}
                        onClick={(e) => e.stopPropagation()}
                        onMouseDown={(e) => e.stopPropagation()}
                      />
                    ) : (
                      <Input
                        type={input.type}
                        placeholder={input.placeholder}
                        value={block.inputs[input.name] || ""}
                        onChange={(e) => onInputChange(input.name, e.target.value)}
                        className="bg-white/20 border-white/30 text-white placeholder:text-white/60 text-sm focus:ring-2 focus:ring-white/50"
                        onClick={(e) => e.stopPropagation()}
                        onMouseDown={(e) => e.stopPropagation()}
                      />
                    )}
                  </div>
                ))}
              </div>
            </ScrollArea>
          </div>
        )}

        {/* 연결된 블록 수 표시 */}
        {connectedBlocks.length > 0 && (
          <div className="absolute -right-2 -top-2 pointer-events-none">
            <Badge className="bg-green-500 text-white text-xs px-1 py-0 animate-pulse">
              🔗 {connectedBlocks.length}
            </Badge>
          </div>
        )}

        {/* 레고 스타일 측면 돌출부 */}
        <div className="absolute left-0 top-1/2 transform -translate-y-1/2 -translate-x-1 pointer-events-none">
          <div className="w-2 h-8 bg-white/20 rounded-l-full"></div>
        </div>
        <div className="absolute right-0 top-1/2 transform -translate-y-1/2 translate-x-1 pointer-events-none">
          <div className="w-2 h-8 bg-white/20 rounded-r-full"></div>
        </div>
      </Card>

      {/* 하단 연결부 (돌출부 - 나오는 부분) */}
      <div className="absolute -bottom-3 left-1/2 transform -translate-x-1/2 z-10 pointer-events-none">
        <div className={`w-12 h-6 rounded-b-xl ${getConnectionStyle(false)} relative`}>
          {/* 레고 스타일 돌출부 */}
          <div className="absolute left-1/2 top-0 transform -translate-x-1/2 w-8 h-4 bg-white/40 rounded-b-lg"></div>
          <div className="absolute left-1/2 top-1 transform -translate-x-1/2 w-6 h-3 bg-white/60 rounded-b-md"></div>
          <div className="absolute left-1/2 top-2 transform -translate-x-1/2 w-4 h-2 bg-white/80 rounded-b-sm"></div>

          {/* 연결 상태 표시 */}
          {isConnectedToBottom && <div className="absolute inset-0 bg-green-400/30 rounded-b-xl animate-pulse"></div>}
        </div>
      </div>

      {/* 드래그 중일 때 자기장 효과 */}
      {isDragging && (
        <>
          <div className="absolute -inset-4 border-2 border-dashed border-yellow-400 rounded-lg opacity-50 animate-pulse pointer-events-none"></div>
          <div className="absolute -top-8 left-1/2 transform -translate-x-1/2 pointer-events-none">
            <div className="bg-yellow-400 text-black text-xs px-2 py-1 rounded-full font-bold animate-bounce">
              연결 가능!
            </div>
          </div>
        </>
      )}

      {/* 연결 성공 효과 */}
      {snapAnimation && (
        <div className="absolute inset-0 pointer-events-none">
          <div className="absolute inset-0 bg-green-400/20 rounded-lg animate-ping"></div>
          <div className="absolute top-1/2 left-1/2 transform -translate-x-1/2 -translate-y-1/2">
            <div className="text-2xl animate-bounce">🔗</div>
          </div>
        </div>
      )}
    </div>
  )
}
