package com.meerkatgram.v1.global.error.custom;

import com.meerkatgram.v1.global.error.constant.CustomErrorCode;
import lombok.Getter;

@Getter
public class BusinessException extends RuntimeException {
    private final CustomErrorCode customErrorCode;

    public BusinessException(CustomErrorCode customErrorCode, String message) {
        super(message);
        this.customErrorCode = customErrorCode;
    }

    /**
     * 다른 예외를 잡아서 BusinessException으로 바꿔 던질 때 사용
     *   - 원인 예외(cause)를 함께 전달해야 로그에 실제 오류가 발생한 위치가 남는다.
     * @param cause 원인이 된 예외
     */
    public BusinessException(CustomErrorCode customErrorCode, String message, Throwable cause) {
        super(message, cause);
        this.customErrorCode = customErrorCode;
    }
}
