import type React from "react"
export interface BlockType {
  id: string
  name: string
  category: string
  color: string
  icon: React.ReactNode
  inputs?: { name: string; type: string; placeholder?: string }[]
  description: string
  blockType?: "start" | "command" | "condition" | "loop" | "variable" | "end"
  canConnectTop?: boolean
  canConnectBottom?: boolean
}

export interface PlacedBlock {
  id: string
  type: string
  x: number
  y: number
  inputs: Record<string, string>
  connections: {
    next?: string
    previous?: string
    children?: string[]
  }
  executionOrder?: number
}

export interface Connection {
  from: { x: number; y: number; blockId: string }
  to: { x: number; y: number; blockId: string }
  active?: boolean
}
