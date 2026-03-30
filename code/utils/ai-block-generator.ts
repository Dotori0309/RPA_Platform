import type { BlockType, PlacedBlock } from "../types/block-types"

interface ParsedInstruction {
  actions: Array<{
    type: string
    params: Record<string, string>
    description: string
  }>
}

export class AIBlockGenerator {
  private blockLibrary: BlockType[]

  constructor(blockLibrary: BlockType[]) {
    this.blockLibrary = blockLibrary
  }

  async parseNaturalLanguage(instruction: string): Promise<PlacedBlock[]> {
    try {
      // Spring Boot 백엔드 API 호출
      const apiUrl = process.env.NEXT_PUBLIC_API_URL || 'http://localhost:8082';
      const response = await fetch(`${apiUrl}/api/marketplace/generate-blocks`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
        },
        credentials: 'include', // 세션 쿠키 전달
        body: JSON.stringify({ instruction }),
      })

      if (!response.ok) {
        const error = await response.json()
        throw new Error(error.error || 'Failed to generate blocks')
      }

      const data = await response.json()
      return (data.blocks || []) as PlacedBlock[]
    } catch (error) {
      console.error('AI generation error:', error)
      // 에러 발생 시 시뮬레이션된 파싱으로 fallback
      const parsed = this.simulateAIParsing(instruction)
      return this.generateBlocks(parsed)
    }
  }

  private simulateAIParsing(instruction: string): ParsedInstruction {
    const actions: ParsedInstruction["actions"] = []
    const lowerInstruction = instruction.toLowerCase()

    // 브라우저 열기 패턴
    if (
      lowerInstruction.includes("구글") ||
      lowerInstruction.includes("google") ||
      lowerInstruction.includes("브라우저")
    ) {
      actions.push({
        type: "browser-start",
        params: {},
        description: "브라우저 열기",
      })

      if (lowerInstruction.includes("구글")) {
        actions.push({
          type: "browser-navigate",
          params: { url: "https://www.google.com" },
          description: "구글 접속",
        })
      }
    }

    // 검색 패턴
    const searchMatch = lowerInstruction.match(/['"]([^'"]+)['"].*검색|검색.*['"]([^'"]+)['"]/)
    if (searchMatch) {
      const searchTerm = searchMatch[1] || searchMatch[2]
      actions.push({
        type: "browser-input",
        params: {
          selector: "input[name='q']",
          text: searchTerm,
        },
        description: `'${searchTerm}' 검색`,
      })

      actions.push({
        type: "browser-click",
        params: { selector: "input[type='submit']" },
        description: "검색 실행",
      })
    }

    // 클릭 패턴
    if (lowerInstruction.includes("클릭") || lowerInstruction.includes("결과")) {
      actions.push({
        type: "browser-click",
        params: { selector: "h3 a" },
        description: "첫 번째 결과 클릭",
      })
    }

    // 이메일 패턴
    if (lowerInstruction.includes("이메일") || lowerInstruction.includes("메일")) {
      actions.push({
        type: "email-send",
        params: {
          to: "user@example.com",
          subject: "자동화 결과",
          body: "자동화가 완료되었습니다.",
        },
        description: "이메일 발송",
      })
    }

    // 스크린샷 패턴
    if (lowerInstruction.includes("스크린샷") || lowerInstruction.includes("캡처")) {
      actions.push({
        type: "screenshot",
        params: { filename: "screenshot.png" },
        description: "스크린샷 저장",
      })
    }

    // 슬랙 패턴
    if (lowerInstruction.includes("슬랙") || lowerInstruction.includes("slack")) {
      const messageMatch = lowerInstruction.match(/['"]([^'"]+)['"]/)
      const message = messageMatch ? messageMatch[1] : "작업 완료"

      actions.push({
        type: "slack-send",
        params: {
          webhook: "https://hooks.slack.com/...",
          message: message,
        },
        description: "슬랙 메시지 전송",
      })
    }

    // 엑셀 패턴
    if (lowerInstruction.includes("엑셀") || lowerInstruction.includes("excel")) {
      if (lowerInstruction.includes("읽기") || lowerInstruction.includes("읽어")) {
        actions.push({
          type: "excel-read",
          params: {
            path: "data.xlsx",
            sheet: "Sheet1",
            cell: "A1",
          },
          description: "엑셀 데이터 읽기",
        })
      }
    }

    // 대기 패턴
    if (lowerInstruction.includes("대기") || lowerInstruction.includes("기다")) {
      actions.push({
        type: "browser-wait",
        params: { seconds: "3" },
        description: "페이지 로드 대기",
      })
    }

    return { actions }
  }

  private generateBlocks(parsed: ParsedInstruction): PlacedBlock[] {
    const blocks: PlacedBlock[] = []
    let yOffset = 50

    parsed.actions.forEach((action, index) => {
      const blockType = this.blockLibrary.find((b) => b.id === action.type)
      if (!blockType) return

      const block: PlacedBlock = {
        id: `${action.type}-${Date.now()}-${index}`,
        type: action.type,
        x: 100,
        y: yOffset,
        inputs: action.params,
        connections: {
          previous: index > 0 ? blocks[index - 1].id : undefined,
          next: undefined,
        },
        executionOrder: index + 1,
      }

      // 이전 블록과 연결
      if (index > 0) {
        blocks[index - 1].connections.next = block.id
      }

      blocks.push(block)
      yOffset += 120 // 블록 간격
    })

    return blocks
  }

  // 자연어 명령어 예시 생성
  generateExamples(): string[] {
    return [
      "구글을 열고 'ChatGPT'를 검색해줘",
      "네이버에 접속해서 '날씨'를 검색하고 스크린샷을 저장해줘",
      "엑셀 파일의 A1 셀을 읽어서 이메일로 보내줘",
      "브라우저를 열고 example.com에 접속한 후 3초 대기해줘",
      "슬랙에 '작업 완료' 메시지를 보내고 브라우저를 닫아줘",
      "구글 스프레드시트를 열어서 데이터를 입력하고 저장해줘",
    ]
  }
}
