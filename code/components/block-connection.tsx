"use client"

import type React from "react"

import { useEffect, useRef } from "react"

interface Connection {
  from: { x: number; y: number }
  to: { x: number; y: number }
  active?: boolean
}

interface BlockConnectionProps {
  connections: Connection[]
  workspaceRef: React.RefObject<HTMLDivElement>
}

export function BlockConnection({ connections, workspaceRef }: BlockConnectionProps) {
  const svgRef = useRef<SVGSVGElement>(null)

  useEffect(() => {
    if (!svgRef.current || !workspaceRef.current) return

    const updateSVGSize = () => {
      if (svgRef.current && workspaceRef.current) {
        const rect = workspaceRef.current.getBoundingClientRect()
        svgRef.current.style.width = `${rect.width}px`
        svgRef.current.style.height = `${rect.height}px`
      }
    }

    updateSVGSize()
    window.addEventListener("resize", updateSVGSize)
    return () => window.removeEventListener("resize", updateSVGSize)
  }, [workspaceRef])

  const createPath = (from: { x: number; y: number }, to: { x: number; y: number }) => {
    const midY = from.y + (to.y - from.y) / 2
    return `M ${from.x} ${from.y} C ${from.x} ${midY}, ${to.x} ${midY}, ${to.x} ${to.y}`
  }

  return (
    <svg ref={svgRef} className="absolute inset-0 pointer-events-none z-10" style={{ width: "100%", height: "100%" }}>
      <defs>
        <marker id="arrowhead" markerWidth="10" markerHeight="7" refX="9" refY="3.5" orient="auto">
          <polygon points="0 0, 10 3.5, 0 7" fill="#6366f1" />
        </marker>
        <marker id="arrowhead-active" markerWidth="10" markerHeight="7" refX="9" refY="3.5" orient="auto">
          <polygon points="0 0, 10 3.5, 0 7" fill="#10b981" />
        </marker>
      </defs>
      {connections.map((connection, index) => (
        <path
          key={index}
          d={createPath(connection.from, connection.to)}
          stroke={connection.active ? "#10b981" : "#6366f1"}
          strokeWidth="3"
          fill="none"
          markerEnd={connection.active ? "url(#arrowhead-active)" : "url(#arrowhead)"}
          className={connection.active ? "animate-pulse" : ""}
        />
      ))}
    </svg>
  )
}
