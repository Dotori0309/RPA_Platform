"use client"

import { useState } from "react"
import { Button } from "@/components/ui/button"
import { Textarea } from "@/components/ui/textarea"
import { Card } from "@/components/ui/card"
import { Badge } from "@/components/ui/badge"
import { Sparkles, Send, Lightbulb } from "lucide-react"

interface NaturalLanguageInputProps {
  onGenerateBlocks: (instruction: string) => void
  isProcessing: boolean
}

const exampleInstructions = [
  "구글을 열고 'ChatGPT'를 검색해줘",
  "엑셀 파일을 열어서 A1 셀의 값을 읽고 이메일로 보내줘",
  "매일 오전 9시에 특정 웹사이트를 열어서 스크린샷을 저장해줘",
  "슬랙에 '작업 완료' 메시지를 보내고 브라우저를 닫아줘",
]

export function NaturalLanguageInput({ onGenerateBlocks, isProcessing }: NaturalLanguageInputProps) {
  const [instruction, setInstruction] = useState("")

  const handleSubmit = () => {
    if (instruction.trim()) {
      onGenerateBlocks(instruction.trim())
      setInstruction("")
    }
  }

  const handleExampleClick = (example: string) => {
    setInstruction(example)
  }

  return (
    <Card className="p-4 mb-4 bg-gradient-to-r from-purple-50 to-blue-50 border-purple-200">
      <div className="flex items-center gap-2 mb-3">
        <Sparkles className="w-5 h-5 text-purple-600" />
        <h3 className="font-semibold text-purple-900">AI 자연어 블록 생성</h3>
        <Badge variant="secondary" className="bg-purple-100 text-purple-700">
          Beta
        </Badge>
      </div>

      <div className="space-y-3">
        <Textarea
          placeholder="예: 구글을 열고 'ChatGPT'를 검색하고 첫 번째 결과를 클릭해줘"
          value={instruction}
          onChange={(e) => setInstruction(e.target.value)}
          className="min-h-20 resize-none"
          onKeyDown={(e) => {
            if (e.key === "Enter" && (e.ctrlKey || e.metaKey)) {
              handleSubmit()
            }
          }}
        />

        <div className="flex items-center justify-between">
          <div className="flex items-center gap-2 text-sm text-gray-600">
            <Lightbulb className="w-4 h-4" />
            <span>Ctrl+Enter로 빠른 실행</span>
          </div>
          <Button
            onClick={handleSubmit}
            disabled={!instruction.trim() || isProcessing}
            className="bg-purple-600 hover:bg-purple-700"
          >
            <Send className="w-4 h-4 mr-2" />
            {isProcessing ? "생성 중..." : "블록 생성"}
          </Button>
        </div>

        <div className="border-t pt-3">
          <p className="text-sm text-gray-600 mb-2">💡 예시 명령어:</p>
          <div className="flex flex-wrap gap-2">
            {exampleInstructions.map((example, index) => (
              <Button
                key={index}
                variant="outline"
                size="sm"
                onClick={() => handleExampleClick(example)}
                className="text-xs h-auto py-1 px-2 whitespace-normal text-left"
              >
                {example}
              </Button>
            ))}
          </div>
        </div>
      </div>
    </Card>
  )
}
