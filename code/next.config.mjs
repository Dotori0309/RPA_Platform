/** @type {import('next').NextConfig} */
const nextConfig = {
  /**
   * Spring Boot에서 정적 파일로 제공하기 위해 static export 설정을 추가합니다.
   * `next buil실행 시 `out` 디렉토리에 정적 파일이 생성됩니다.
   */
  output: 'export',
  typescript: {
    ignoreBuildErrors: true,
  },
  images: {
    unoptimized: true,
  },
}

export default nextConfig
